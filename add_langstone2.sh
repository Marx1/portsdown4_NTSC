#!/bin/bash

# Install script to add Langstone V2 to Portsdown 4

############ Set Environment Variables ###############

PCONFIGFILE="/home/pi/rpidatv/scripts/portsdown_config.txt"

############ Function to Write to Config File ###############

set_config_var() {
local config_tmp
config_tmp=$(mktemp -- "$3.tmp.XXXXXXXX") || return 1
if lua - "$1" "$2" "$3" <<'PORTSDOWN_CONFIG_LUA' > "$config_tmp"
local key=assert(arg[1])
local value=assert(arg[2])
local fn=assert(arg[3])

-- Portsdown config input: retain text values; remove CRLF and optional UTF-8 BOM.
local function fail(message)
  io.stderr:write("Portsdown config: ", fn, ": ", key, ": ", message, "\n")
  os.exit(1)
end

local function clean_line(line, first)
  if line:find("%z") then fail("embedded NUL in configuration") end
  if first then line = line:gsub("^\239\187\191", "") end
  return (line:gsub("\r+$", ""))
end

local function parse(line)
  -- Keep legacy support for a leading # on config entries.
  return line:match("^#?%s*([^=]-)%s*=(.*)$")
end

local function numeric_type(name)
  local base = name:match("^[dt]%d+(.+)$") or name
  if name:match("^psr%d+$") or name:match("^[qt]sr%d+$") then return "symbolrate" end
  if name:match("^pfreq%d+$") then return "freqoutput" end
  if name:match("^[qt]freq%d+$") then return "freq0" end
  if name:match("^2nd") then base = name:sub(4) end
  return base
end

local integer_keys = { freq=true, symbolrate=true, expports=true, limegain=true, explevel=true, muntjacgain=true, plutopwr=true, rfpower=true, fec=true, pidstart=true, pidvideo=true, pidaudio=true, pidpmt=true, serviceid=true, gpio_i=true, gpio_q=true, analogcaminput=true, analogcamstandard=true, outputstandard=true, micgain=true, adfref=true, upsample=true, guard=true, udpport=true, udpinport=true, udpoutport=true, lkvport=true, vlcvolume=true, qoffset=true, sr0=true, sr1=true, freq0=true, freq1=true, tstimeout=true, tstimeout1=true, scanwidth=true, scanwidth1=true, chan=true, chan1=true, euport=true, usport=true, jpport=true, auport=true, testport=true }
local decimal_keys = { freqoutput=true, attenlevel=true, limecalfreq=true }
local bounds = { symbolrate={1, 2147483}, expports={0, 31}, limegain={0, 100}, freqoutput={0, nil}, sr0={1, nil}, sr1={1, nil}, adfref={1, nil}, udpport={1, 65535}, udpinport={1, 65535}, udpoutport={1, 65535}, lkvport={1, 65535}, euport={1, 65535}, usport={1, 65535}, jpport={1, 65535}, auport={1, 65535}, testport={1, 65535}, pidstart={0, 8191}, pidvideo={0, 8191}, pidaudio={0, 8191}, pidpmt={0, 8191}, serviceid={0, 65535} }
local required = { symbolrate=true, expports=true, freqoutput=true, fec=true, limegain=true, attenlevel=true, adfref=true, udpinport=true, udpoutport=true }

local function validate(value)
  if value:find("[%z\1-\8\10-\31\127]") then fail("invalid control character") end
  local kind = numeric_type(key)
  if not integer_keys[kind] and not decimal_keys[kind] then return value end
  value = value:match("^%s*(.-)%s*$")
  local valid
  if integer_keys[kind] then
    valid = value:match("^[+-]?%d+$")
  else
    valid = value:match("^[+-]?%d+%.?%d*$") or value:match("^[+-]?%.%d+$")
  end
  local number = valid and tonumber(value)
  if not number or number ~= number or math.abs(number) == math.huge then
    fail("expected a " .. (integer_keys[kind] and "decimal integer" or "decimal number"))
  end
  -- All integer fields here are consumed as signed integers by the existing code.
  if integer_keys[kind] and (number < -2147483648 or number > 2147483647) then
    fail("integer outside supported range")
  end
  local limit = bounds[kind]
  if limit and ((limit[1] and number < limit[1]) or (limit[2] and number > limit[2])) then
    fail("number outside supported range")
  end
  -- Canonical decimal integers avoid Bash interpreting 08/09 as octal.
  if integer_keys[kind] then return string.format("%.0f", number) end
  return (value:gsub("^%+", ""))
end

if key == "" or key:find("[%c=]") then fail("invalid key") end
value = validate(value)
local file, err = io.open(fn, "r")
if not file then fail(err or "cannot open file") end
local first, made_change = true, false
for line in file:lines() do
  line = clean_line(line, first)
  first = false
  local name = parse(line)
  if name == key then
    line = key .. "=" .. value
    made_change = true
  end
  print(line)
end
file:close()
if not made_change then print(key .. "=" .. value) end
PORTSDOWN_CONFIG_LUA
then
  if chmod --reference="$3" "$config_tmp" && mv -f -- "$config_tmp" "$3"; then
    return 0
  fi
fi
rm -f -- "$config_tmp"
return 1
}

############################################################

# Amend the sources.list to legacy
sudo bash -c 'echo -e "deb http://legacy.raspbian.org/raspbian/ buster main contrib non-free rpi" > /etc/apt/sources.list' 

# First, update packages to the latest standard

sudo dpkg --configure -a                         # Make sure that all the packages are properly configured
sudo apt-get clean                               # Clean up the old archived packages
sudo apt-get update --allow-releaseinfo-change   # Update the package list
sudo apt-get -y dist-upgrade                     # Upgrade all the installed packages to their latest version

# Langstone packages to install
sudo apt-get -y install gr-iio
sudo apt-get -y install gnuradio
sudo apt-get -y install raspi-gpio
sudo apt-get -y install doxygen
sudo apt-get -y install swig


echo "#################################"
echo "##        Install gr-limesdr   ##"
echo "#################################"

git clone https://github.com/myriadrf/gr-limesdr.git
cd gr-limesdr
mkdir build
cd build
cmake ..
make
sudo make install
sudo ldconfig
cd /home/pi

echo
# Install libiio and dependencies if required (may already be there for Pluto SigGen)
if [ ! -d  /home/pi/libiio ]; then
  echo "Installing libiio"
  echo
  git clone https://github.com/analogdevicesinc/libiio.git
  cd libiio
  cmake ./
  make all
  sudo make install
  cd /home/pi
else
  echo "Found libiio installed"
  echo
fi

# Enable i2c support
sudo raspi-config nonint do_i2c 0

echo "###################################"
echo "##     Installing Langstone V2   ##"
echo "###################################"

# Delete Langstone V1
sudo rm -rf /home/pi/Langstone >/dev/null 2>/dev/null

cd /home/pi
git clone https://github.com/g4eml/Langstone-V2.git
mv Langstone-V2 Langstone
cd Langstone
chmod +x build
chmod +x run_lime
chmod +x stop_lime
chmod +x run_pluto
chmod +x stop_pluto
chmod +x update
chmod +x set_pluto
chmod +x set_sdr
chmod +x set_sound
chmod +x run_both
chmod +x stop_both
./build

cd /home/pi

# Record the correct version in the config file
set_config_var langstone v2lime $PCONFIGFILE


echo "#################################"
echo "##       Reboot and Start      ##"
echo "#################################"

#Reboot and start
sudo reboot now


