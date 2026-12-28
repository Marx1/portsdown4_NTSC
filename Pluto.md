This version DOES support the original software as built per the [BATC Pluto Wiki page] (https://wiki.batc.org.uk/Portsdown_4_Pluto) however I do NOT recommend it.
This is because that software is VERY old, (2020) and does NOT support pilots, small frames, or the pluto plus.

Here's how to build the latest version, and patch it to support pilots:

1. Install drivers from https://wiki.analog.com/university/tools/pluto/drivers/windows

2. Open cover, Hold DFU button while powering on

3. Download and extract https://github.com/analogdevicesinc/plutosdr-fw/releases/download/v0.32/plutosdr-fw-v0.32.zip

4. Open a command prompt and go to the directory where you extracted the above firmware, then run each of the following commands. If it fails use 

```
"C:\Program Files\Analog Devices\PlutoSDR-M2K\dfu-util.exe" -l
```
 
 To list the DFU devices, if it doesn't list, to back to step 3.

```
"C:\Program Files\Analog Devices\PlutoSDR-M2K\dfu-util.exe" -a boot.dfu -D boot.dfu
"C:\Program Files\Analog Devices\PlutoSDR-M2K\dfu-util.exe" -a uboot-env.dfu -D uboot-env.dfu
"C:\Program Files\Analog Devices\PlutoSDR-M2K\dfu-util.exe" -a firmware.dfu -D pluto.dfu
```

5. Once done, Power off/Unplug. wait 2 minutes. yes. 2 minutes. 
   - IF you're using a Pluto Plus, Locate the jumpers in the front corner by the TX1 SMA connector. Move jumper to URST and MIO52. It's really hard to see, it should have 1 pin towards the USB connectors. 
   Plug it back in.

6. (Optional, Recomended) open a web browser to http://192.168.2.1 and scroll down to the bottom, you should see a Version information table, and it should show V0.32

7. download https://www.f5uii.net/wp-content/uploads/2021/03/pluto.zip 

8. Locate the drive called "PlutoSDR" and copy pluto.frm from the above file to the root of the drive.

9. Eject/unmount the drive (Right click, Eject) ***DO NOT TURN THE POWER OFF/UNPLUG.***   This starts the V0303 upgrade.

10. SSH to 192.168.2.1
    Username: root
    password: analog

    Once connected run the following commands:

```
fw_setenv attr_name compatible
fw_setenv attr_val ad9631
fw_setenv compatible ad9631
fw_setenv maxcpus
device_format_jffs2
pluto_reboot reset
```
The pluto will reboot.

11. Access the main page here:  http://192.168.2.1/setup.php

    At the top, set the Main Mode to DATV

    Set DATV Operating mode to RTMP 

    Apply Settings.

12. Click System, then [Maintenance] (http://192.168.2.1/maintenance.php)

13. Download The Pluto Pilots patch, and extract the patch.zip file

14. At the top of the screen, Click browse, locate the patch.zip file Click upload.

15. You should see this in the window below:

```
  1
   Loaded
Archive:  /mnt/jffs2/patch.zip
  Length      Date    Time    Name
---------  ---------- -----   ----
        0  08-21-2022 13:28   root/
     3772  12-11-2026 08:21   root/rtmppluto.sh
     4309  12-11-2026 08:21   root/rtmppluto_transcode.sh
    20225  12-11-2026 00:54   www/index.html
 --------                     -------
    28306                     4 files
```

You're done!