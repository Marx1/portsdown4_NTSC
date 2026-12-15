![portsdown banner](/doc/img/Portsdown_4.jpg)
# Portsdown Buster Build For RPi 4

**The Portsdown 4** is a DVB-S and DVB-S2 digital television system for the Raspberry Pi 4.  The core of the system was written by Evariste Courjaud F5OEO and is maintained by him.  This BATC Version, known as the Portsdown, has been developed by a team of BATC members for use with a LimeSDR, Pluto or a DATV Express PCB and a MiniTiouner or Knucker tuner.  The intention is that the design should be reproducible by someone who has never used Linux before.  Detailed instructions on loading the software are listed below, and further details of the complete system design and build are on the BATC Wiki at https://wiki.batc.org.uk/The_Portsdown_Transmitter.  There is a Forum for discussion of the project here: https://forum.batc.org.uk/viewforum.php?f=103

This version is based on Raspberry Pi OS Buster Lite and is only compatible with the Raspberry Pi 4 and 7 inch screen (or DFRobot 5 inch DSI Screen).  

Our thanks to Evariste, Heather, Charles and all the other contributors to this community project.  All code within the project is GPL.

# Recommended modulator

These are main modulators that we've tested:
- Lime Mini
- Alam Pluto (The blue one from Analog Devices)
- [Pluto Plus](https://www.amazon.com/Software-Transceiver-70MHz-6GHz-Upgradeable-Zynq-7010/dp/B0GXMZTS4P)
- DATV Express (No longer available)
- [Muntjac](https://batc.org.uk/shop/muntjac/)  70cm/2.4ghz only

Currently the best is the Pluto/Pluto Plus, followed by the Lime and the DATV Express. 

**Portsdown 4 does NOT support the BATC Filter Modulator board  or the "Fred Board" made by Fred Coe WB6ASU You need the Portsdown 2020 code for that.**

# Known working Input, output and Encoding settings

| Video Source   | Video Format | Modulator Hardware | Modulation[^1] | Encoder | Text overlay supported? | Supported FPS | Quality Scale | Works with W6CX |
| :------------: | :----------: | :----------------: | :----------: | :-----: | :---------------------: | :-----------: | :-----------: | :-----------: |
| Comp Vid       | 4:3 (480p)   | Lime Mini          | DVB-S        | MPEG-2   | Yes                     | 29.97         | Average      | Yes, Both inputs |
| Comp Vid       | 4:3 (480p)   | Lime Mini          | DVB-S2       | MPEG-2   | Yes                     | 30            | Average      | Yes, 1273 only  |
| Comp Vid       | 4:3 (480p)   | Lime Mini          | DVB-S2       | H264    | No                      | 30            | Average      | Yes, 1273 only  |
| Logitech C920X[^2] | 4:3 (480p)[^3] | Lime Mini          | DVB-S        | MPEG-2   | Yes                     | 30            | Good         | Yes, Both inputs |
| Logitech C920X[^2] | 4:3 (480p)[^3] | Lime Mini          | DVB-S2       | MPEG-2   | Yes                     | 30            | Good         | Yes, 1273 only  |
| Logitech C920X[^2] | 4:3 (D1)[^4]   | Lime Mini          | DVB-S2       | H264    | No                      | 30            |   Good        | Not recommended, Both Inputs  |
| Logitech C920X[^2] | 720P           | Lime Mini          | DVB-S        | MPEG-2   | Yes                      | 10            | Good, Low FPS | Yes, Both inputs |
| Logitech C920X[^2] | 4:3 (480p)[^3] | Pluto Plus (0303 Firmware) | DVB-S        | MPEG-2   | Yes                     | 30            | Good         | Yes, Both inputs |
| Logitech C920X[^2] | 4:3 (480p)[^3] | Pluto Plus (0303 Firmware) | DVB-S2       | MPEG-2   | Yes                     | 30            | Good         | Yes, Both inputs  |
| Logitech C920X[^2] | 4:3 (480p)[^3] | Pluto Plus (0303 Firmware) | DVB-S2       | H264    | Not at this time         | 30            |   Good        | Yes, 1273 only |
| Logitech C920X[^2] | 720P           | Pluto Plus (0303 Firmware) | DVB-S2        | H264  | Not at this time          | ~30  [^6]          | Good | Yes, 1273 only |
| Logitech C920X[^2] | 1080p          | Pluto Plus (0303 Firmware) | DVB-S2        | H264   | Not at this time         | ~30 [^6]          | Good | Yes, 1273 only  |
| Logitech C920X[^2] | 720P           | Pluto Plus (0303 Firmware) | DVB-S        | H264  | Not at this time      | ~30  [^6]          | Good | Not recommended, 1273 only |
| Logitech C920X[^2] | 1080p          | Pluto Plus (0303 Firmware) | DVB-S        | H264   | Not at this time         | ~30 [^6]          | Good | Not recommended, 1273 only  |
| Elgato Camlink 4K [^5] | 4:3 (480p)       | Lime Mini          | DVB-S       | MPEG-2   | Not at this time       | 30            | Good, Aspect ratio compressed | Yes, Both inputs | 
| Elgato Camlink 4K [^5] | 720P      | Lime Mini          | DVB-S       | MPEG-2    | No                      | 30            | Good to Great, Limited by synbol rate  | Not recommended, 1273 only |
| Elgato Camlink 4K [^5] | 1080P       | Lime Mini          | DVB-S       | MPEG-2   | No                      | 30            | Good to Great, Limited by synbol rate | Not recommended, 1273 only |
| Elgato Camlink 4K [^5] | 4:3 (480p)       | Lime Mini          | DVB-S2      | MPEG-2    | No                      | 30            | Good, Aspect ratio compressed |  Yes, 1273 only |
| Elgato Camlink 4K [^5] | 720P       | Lime Mini          | DVB-S2       | MPEG-2    | No                      | 30            | Good, Limited by synbol rate  | Not recommended, 1273 only |
| Elgato Camlink 4K [^5] | 1080P       | Lime Mini          | DVB-S2       | H264  | No                      | 30            | Average, Limited by synbol rate |Not recommended, 1273 only |
| Elgato Camlink 4K [^5] | 4:3 (480p)       | Lime Mini          | DVB-S2      | H264   | No                      | 30            | Good, Aspect ratio compressed | Yes, 1273 only |
| Elgato Camlink 4K [^5] | 720P       | Lime Mini          | DVB-S2       | H264   | No                      | 30            | Great | Yes, 1273 only |
| Elgato Camlink 4K [^5] | 1080P       | Lime Mini          | DVB-S2       | H264  | No                      | 30            | Great to Amazing, Depends on synbol rate | Yes, 1273 only |




[^1]: For Modulation, We've only tested DVB-S vs S2, not each subtype of S2 (IE QPSK, 8PSK, 16PSK) or each FEC, as this doesn't really matter - It just increases the available bandwidth (and thus quality at 720p/1080p), and handles link-quality (FEC) The main item here is that S and S2 work with MPEG2 and H264.

[^2]: The device tested was bought from Amazon on 11/20/2026, so it's the latest version. There are limits to it's resolution, and video format. Most cameras run MJPEG and devices convert it, however with how portsdown is done, H264 can't do this, It only supports YUYV or YUV420 - normal broadcast image formats. When the camera runs in YUYV mode, above 800x448 FPS drops off dramatically. At 720p it's 10FPS, and 1080p it's 5fps. Using MJPEG is not available for anything but the Pluto due to overhead issues trying to convert MJPEG.

[^3]: The Logitech C920x does not support normal 480p or 480i natively. This is 864x480 MJPEG cut down to 720p.

[^4]: The Logitech C920x does not support normal 480p or 480i natively. This is re-sized 640x480 being handled by the avc2ts encoder, and can not be fixed due to footnote 2 above.

[^5]: The Elgato Camlink 4K was tested with a 1080p input video from a laptop. The device supports 480p,720p,1080p and 2160p inputs (and some others).  It scales video on device, and Portsdown selects one of the first 3 video sizes. While 720p and 1080p work, they do drop some frames, fast motion may be blurry.

[^6]: The Pluto has a different transmit chain than all the other devices, this lets us use FFMPEG  to capture MJPEG and convert it, and the Pluto does the heavy lifting on the modulation. This lets us do 1080p. FFMPEG will still do frame insertion to get it to 30fps, and 1080p on a PI4 is still a lot of work; so your quality may vary. Using DVB-S at 720p/1080p will cause bigger quality/performance issues due to increased compression.

Item of warning: Analog in (CompVid) does NOT support 720p, or 1080p. You can play with the 16:9 but it's a non-standard resolution and depending on how your repeater is setup (I.E Breaks back down to analog video vs all digital) it can cause squished video.

# Pluto, Pluto Plus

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





# Installation for BATC Portsdown RPi 4 Version

The preferred installation method only needs a Windows PC connected to the same (internet-connected) network as your Raspberry Pi.  Do not connect a keyboard or HDMI display directly to your Raspberry Pi.

1. First download the 2023-05-03 release of Raspberry Pi OS Lite (Legacy) on to your Windows PC from here 
https://downloads.raspberrypi.org/raspios_oldstable_lite_armhf/images/raspios_oldstable_lite_armhf-2023-05-03/2023-05-03-raspios-buster-armhf-lite.img.xz

2. Unzip the image (using 7zip as it is a .xz compressed file) and then transfer it to a Micro-SD Card using Win32diskimager https://sourceforge.net/projects/win32diskimager/ OR the official raspberry pi imager. (If you use the official raspberry pi imager, DO NOT customize anything outside of adding SSH keys or timezone. The username MUST stay pi.)

3. Look at the card with windows explorer; the volume should be labeled "boot".  
   Create a new empty file called ssh in the top-level (root) directory by right-clicking, selecting New, Text Document, and then change the name to ssh (not ssh.txt).  
   You should get a window warning about changing the filename extension.  Click OK.  
   **If you do not get this warning, you have created a file called ssh.txt and you need to rename it ssh.**
     IMPORTANT NOTE: by default, Windows (all versions) hides the .txt extension on the ssh file.  To change this, in Windows Explorer, select File, Options, click the View tab, and then untick "Hide extensions for known file types". Then click OK.

4. If you have a Pi Camera and/or touchscreen display, you can connect them now.  Power up the RPi with the new card inserted, and a network connection.  Do not connect a keyboard or HDMI display to the Raspberry Pi. 

5. Find the IP address of your Raspberry Pi using an IP Scanner (such as Advanced IP Scanner http://filehippo.com/download_advanced_ip_scanner/ for Windows, or Fing on an iPhone) to get the RPi's IP address. If you use Ubiquiti Unifi, you can find it in your Unifi console.

6. From your windows PC use Putty (http://www.chiark.greenend.org.uk/~sgtatham/putty/download.html) to log in to the IP address that you noted earlier.  You will get a Security warning the first time you try; this is normal.

7. Log in (user: pi, password: raspberry) then cut and paste the following code in, one line at a time:

```sh
wget https://raw.githubusercontent.com/Marx1/portsdown4_NTSC/master/install_portsdown.sh
chmod +x install_portsdown.sh
./install_portsdown.sh -u Marx1
```

  The initial build can take between 45 minutes and one hour, however it does not need any user input, so go and make a cup of coffee and keep an eye on the touchscreen.  When the build is finished the Pi will reboot and start-up with the touchscreen menu.

8. Access the portsdown menu via /home/pi/rpidatv/scripts/menu.sh




