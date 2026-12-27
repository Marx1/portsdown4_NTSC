#!/usr/bin/env python3
"""Host-side regression tests: no GPIO or RF hardware required.

Run from the source tree with Python 3, bash, Lua and a C compiler.
Set PORTSDOWN_TEST_LUA to a Lua-compatible executable if needed.
"""
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
LUA = os.environ.get("PORTSDOWN_TEST_LUA", "lua")
FIXTURE = (b"\xef\xbb\xbfsymbolrate= 2222 \r\n"
           b"expports=02\n"
           b"freqoutput=1274.125\r\n"
           b"attenlevel=-10.00\r\n"
           b"label=  text with spaces  \r\n"
           b"literal.key=a=b\r\n"
           b"attenuator=NONE\r\n"
           b"startup=Display_boot\r\n"
           b"modeoutput=LIMEMINI\r\n")

def run(cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, **kw)

def definitions():
    for p in sorted(ROOT.rglob("*.sh")):
        if ".git" in p.parts:
            continue
        for match in re.finditer(
                r"(?ms)^(get_config_var|get-config_var|set_config_var)\(\) \{\n.*?^\}", p.read_text(errors="replace")):
            yield p, match[1], match[0]

class ConfigIO(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.work = Path(self.temp.name)
        self.cfg = self.work / "config.txt"
        self.cfg.write_bytes(FIXTURE)

    def lua_env(self):
        path = shutil.which(LUA) or (LUA if Path(LUA).is_file() else None)
        if not path:
            self.skipTest("Lua is not installed")
        # Keep production scripts unchanged even when using an alternate Lua executable.
        bindir = self.work / "bin"
        bindir.mkdir(exist_ok=True)
        link = bindir / "lua"
        if not link.exists():
            link.symlink_to(Path(path).resolve())
        return dict(os.environ, PATH=str(bindir) + os.pathsep + os.environ["PATH"])

    def invoke(self, body, name, key, *args):
        return run(["bash", "-c", body + '\n' + name + ' "$@"', "test", key, *map(str, args)], env=self.lua_env())

    def test_every_lua_reader(self):
        readers = [(p, name, body) for p, name, body in definitions() if name != "set_config_var"]
        self.assertGreaterEqual(len(readers), 52)
        for p, name, body in readers:
            with self.subTest(script=str(p), function=name):
                for key, expected in (
                        ("symbolrate", "2222"), ("expports", "2"), ("freqoutput", "1274.125"),
                        ("attenlevel", "10.00" if name == "get-config_var" else "-10.00"),
                        ("label", "  text with spaces  "), ("literal.key", "a=b")):
                    result = self.invoke(body, name, key, self.cfg)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertEqual(result.stdout, expected + "\n")
                result = self.invoke(body, name, "optional_missing", self.cfg)
                self.assertEqual((result.returncode, result.stdout), (0, ""))
                for bad in ("abc", "", "12x", "0", "9999999999"):
                    self.cfg.write_text("symbolrate=" + bad + "\n")
                    result = self.invoke(body, name, "symbolrate", self.cfg)
                    self.assertNotEqual(result.returncode, 0)
                    self.assertEqual(result.stdout, "")
                self.cfg.write_text("expports=32\n")
                self.assertNotEqual(self.invoke(body, name, "expports", self.cfg).returncode, 0)
                self.cfg.write_text("label=other\n")
                self.assertNotEqual(self.invoke(body, name, "symbolrate", self.cfg).returncode, 0)
                self.cfg.write_bytes(FIXTURE)

    def test_every_lua_writer(self):
        writers = [(p, name, body) for p, name, body in definitions() if name == "set_config_var"]
        self.assertGreaterEqual(len(writers), 5)
        for p, name, body in writers:
            with self.subTest(script=str(p)):
                self.cfg.write_bytes(FIXTURE)
                result = self.invoke(body, name, "expports", "31", self.cfg)
                self.assertEqual(result.returncode, 0, result.stderr)
                old = self.cfg.read_bytes()
                self.assertNotIn(b"\r", old)
                self.assertIn(b"expports=31\n", old)
                self.assertIn(b"label=  text with spaces  \n", old)
                self.assertNotEqual(self.invoke(body, name, "expports", "32", self.cfg).returncode, 0)
                self.assertEqual(self.cfg.read_bytes(), old)
                self.assertNotEqual(self.invoke(body, name, "label", "bad\nline", self.cfg).returncode, 0)
                self.assertEqual(self.cfg.read_bytes(), old)
                self.assertNotEqual(self.invoke(body, name, "label", "value", self.work / "missing").returncode, 0)
                self.assertFalse((self.work / "missing").exists())

    def test_filter_gpio_only_after_validation(self):
        env = self.lua_env()
        gpio = self.work / "bin" / "gpio"
        gpio.write_text('#!/bin/bash\nprintf "%s\\n" "$*" >> "$GPIO_LOG"\n')
        gpio.chmod(0o755)
        log = self.work / "gpio.log"
        env["GPIO_LOG"] = str(log)
        for name in ("ctlfilter.sh", "ctlSR.sh"):
            script = self.work / name
            script.write_text((ROOT / "scripts" / name).read_text().replace(
                "/home/pi/rpidatv/scripts/portsdown_config.txt", str(self.cfg)))
            self.cfg.write_bytes(FIXTURE)
            log.write_text("")
            result = run(["bash", str(script)], env=env)
            self.assertEqual(result.returncode, 0, result.stderr)
            gpio_log = log.read_text().splitlines()
            self.assertIn("-g write 16 0", gpio_log)
            self.assertIn("-g write 26 1", gpio_log)
            self.assertIn("-g write 20 1", gpio_log)
            if name == "ctlfilter.sh":
                self.assertIn("-g write 19 1", gpio_log)
                self.assertIn("-g write 12 0", gpio_log)
            for bad in (b"symbolrate=bad\r\nexpports=2\n", b"expports=2\n"):
                self.cfg.write_bytes(bad)
                log.write_text("")
                self.assertNotEqual(run(["bash", str(script)], env=env).returncode, 0)
                self.assertEqual(log.read_text(), "")
            if name == "ctlfilter.sh":
                self.cfg.write_bytes(b"symbolrate=2222\nexpports=32\n")
                self.assertNotEqual(run(["bash", str(script)], env=env).returncode, 0)
                self.assertEqual(log.read_text(), "")

    def test_c_parser(self):
        compiler = shutil.which("cc")
        if not compiler:
            self.skipTest("C compiler is not installed")
        source = self.work / "probe.c"
        source.write_text(r'''
#include "config_io.h"
#include <assert.h>
int main(int argc, char **argv)
{
  assert(argc == 2);
  char *path = argv[1];
  char value[32] = {0};
  assert(pd_config_read(path, "symbolrate", value, sizeof value) == PD_CONFIG_OK);
  assert(!strcmp(value, "2222"));
  assert(pd_config_read(path, "literal.key", value, sizeof value) == PD_CONFIG_OK);
  assert(!strcmp(value, "a=b"));
  assert(pd_config_read(path, "label", value, sizeof value) == PD_CONFIG_OK);
  assert(!strcmp(value, "  text with spaces  "));
  assert(pd_config_read(path, "label", value, 4) == PD_CONFIG_INVALID);
  assert(!strcmp(value, "  text with spaces  "));
  strcpy(value, "default");
  assert(pd_config_read(path, "missing", value, sizeof value) == PD_CONFIG_MISSING);
  assert(!strcmp(value, "default"));
  assert(pd_config_write(path, "expports", "31") == PD_CONFIG_OK);
  assert(pd_config_write(path, "expports", "32") == PD_CONFIG_INVALID);
  assert(pd_config_read(path, "expports", value, sizeof value) == PD_CONFIG_OK);
  assert(!strcmp(value, "31"));
  assert(pd_config_write(path, "label", "bad\nline") == PD_CONFIG_INVALID);
  assert(pd_config_read(path, "label", value, sizeof value) == PD_CONFIG_OK);
  FILE *f = fopen(path, "a"); assert(f);
  fputs("udpinport=99999\n", f); fclose(f);
  assert(pd_config_read(path, "udpinport", value, sizeof value) == PD_CONFIG_INVALID);
  return 0;
}
''')
        binary = self.work / "probe"
        compiled = run([compiler, "-std=gnu11", "-Wall", "-Wextra", "-Werror",
                        "-I", str(ROOT / "src"), str(source), "-o", str(binary)])
        self.assertEqual(compiled.returncode, 0, compiled.stderr)
        result = run([str(binary), str(self.cfg)])
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn(b"\r", self.cfg.read_bytes())

if __name__ == "__main__":
    unittest.main(verbosity=2)
