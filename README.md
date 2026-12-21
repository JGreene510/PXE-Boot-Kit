==============================================================================
  PXE BOOT KIT  -  START HERE
==============================================================================

WHAT THIS DOES
  Turns a Windows computer into a "network boot server" so other
  computers can boot installers and tools over the network, with no USB
  sticks. Nothing gets installed on your computer. When you are done, you
  delete one folder.

WHAT YOU NEED
  * This computer (the SERVER), on your home network. Wi-Fi is OK, but see
    the notes at the bottom.
  * The computer you want to boot (the CLIENT). It must be connected to
    your router with an ETHERNET CABLE. PXE does not work over Wi-Fi on the
    client. (A USB Ethernet adapter works on many machines.)
  * The client must use UEFI (you said all yours do).
  * An internet connection on both (netboot.xyz downloads installers from
    the internet when you pick one from its menu).

------------------------------------------------------------------------------
STEP 1 - Run the setup file
------------------------------------------------------------------------------
  1. If you are looking at this inside the zip file: right-click the zip,
     choose "Extract All...", and open the extracted folder.
  2. Double-click   2_Run_Setup.bat
  3. If Windows shows a blue "Windows protected your PC" box, click
     "More info", then "Run anyway". (This appears because the file came
     from a zip. If you want to check what it does first, right-click
     Setup-PXE.ps1, choose Open with > Notepad. It is short and commented.)
  4. A black window runs for a few seconds. It will:
       - make a folder called PXE on your Desktop
       - download the netboot.xyz boot file into it
       - show you this computer's IP address(es)
       - open the Tiny PXE Server download page and the PXE folder
  5. Write down or remember the IP address for your Wi-Fi adapter. It is
     also saved in the PXE folder in MY_IP_ADDRESS.txt.

------------------------------------------------------------------------------
STEP 2 - Download Tiny PXE Server
------------------------------------------------------------------------------
  1. On the web page that opened, download Tiny PXE Server (a zip file).
     Use the author's page, not a random download site.
     Note: it has not been updated since about 2019, but it is still widely
     used for exactly this job.
  2. Right-click the downloaded zip, choose "Extract All...", and extract it
     INTO the PXE folder on your Desktop.
  3. Check: you should see pxesrv.exe directly inside the PXE folder, next
     to netboot.xyz.efi. If it ended up inside another sub-folder, move all
     its contents up into the PXE folder.

------------------------------------------------------------------------------
STEP 3 - Start Tiny PXE Server
------------------------------------------------------------------------------
  1. Right-click pxesrv.exe and choose "Run as administrator".
  2. Windows Firewall will ask about network access. Tick PRIVATE networks
     and click "Allow access". If you skip this, nothing will work.

------------------------------------------------------------------------------
STEP 4 - Settings inside Tiny PXE Server
------------------------------------------------------------------------------
  (Labels can differ a little between versions. Match them as best you can.)

    Option 54 / Server IP ..... your computers IP (from Step 1)
    proxyDHCP ................. CHECKED (ON)
         This lets your router keep handing out normal addresses. Do NOT
         run a second normal DHCP server on your home network.
    Boot file / Filename ...... netboot.xyz.efi  (**Please use the version of this downloaded from THIS repo, the one auto-downloaded is deprecated!**)
    Root / TFTP folder ........ the PXE folder on your Desktop
    Then click ................ Online

  ALTERNATIVE: instead of clicking boxes, you can open config.ini in
  Notepad (in the PXE folder) and make sure these lines say:
       root=   (the full path to your PXE folder)
       filename=netboot.xyz.efi
       proxydhcp=1
       poolsize=0
  Save it, then start pxesrv.exe again.

  Leave Tiny PXE Server running while you boot the other computer. Its log
  window will show activity when the other computer connects.

------------------------------------------------------------------------------
STEP 5 - Boot the other computer
------------------------------------------------------------------------------
  1. Plug the other computer into your router with an Ethernet cable.
  2. Turn it on and tap its boot-menu key right away. Common keys: F12, F11,
     F9, Esc (Dell: F12, HP: F9 or Esc, Lenovo: F12 or Enter then F12).
  3. Choose the entry that says "UEFI: PXE", "UEFI: IPv4 Network",
     "Network Boot", or similar. Pick the IPv4 one if there are several.
  4. After a short wait you should see the netboot.xyz menu. Pick what you
     want to boot or install. Big files download from the internet, so
     the first load of an item can take a few minutes.

------------------------------------------------------------------------------
IF IT DOESN'T WORK (go top to bottom)
------------------------------------------------------------------------------
  * Other computer says "no boot file", "no media", or times out:
      1. Firewall. Quit Tiny PXE, start it again as administrator, and
         allow it on Private networks when asked. Windows Security >
         Firewall & network protection > "Allow an app through firewall"
         is where you can check or fix this later.
      2. Wrong IP/adapter selected in Tiny PXE. Use the Wi-Fi adapter's IP.
      3. Your router may block Wi-Fi and wired devices from talking to each
         other ("AP isolation" or "client isolation"). Turn it off in the
         router settings, and make sure this computer is on the main Wi-Fi,
         not a guest network.
      4. Still nothing: a cheap USB Ethernet adapter ($10-15) on this
         computer, plugged into the router, is the most reliable fix.
  * It loads the boot file, then keeps restarting or looping:
      In Tiny PXE, turn OFF the option about a separate filename for iPXE
      ("Filename if user-class=iPXE"), then go Offline and Online again.
  * Message about Secure Boot, "security violation", or "access denied":
      Try netboot.xyz-metal.efi as the Boot file (if the setup script
      downloaded it), or turn Secure Boot off in that computer's BIOS/UEFI
      settings for the test.
  * Menu appears but a download fails:
      The other computer needs working internet through the router.
  * Two things handing out addresses / network weirdness:
      Make sure proxyDHCP is ON and poolsize=0.

------------------------------------------------------------------------------
WHEN YOU ARE DONE
------------------------------------------------------------------------------
  1. Close Tiny PXE Server.
  2. Delete the PXE folder from your Desktop. (Keep this kit if you want to
     do it again: just run the setup file again.)
  3. Optional: remove the firewall rule Windows created, under Windows
     Security > Firewall & network protection > Allow an app through
     firewall.

------------------------------------------------------------------------------
GOOD TO KNOW
------------------------------------------------------------------------------
  * Wi-Fi on the server is a "try it and see" setup. It often works, but if
    the other computer never finds the server, Wi-Fi is the first suspect.
  * Only run this on a network you control (home). Do not run it at work or
    school: it can interfere with their network.
  * netboot.xyz is a third-party service that fetches installers from the
    internet each time. Always check you are picking the official entry for
    the operating system you want.
  * Everything here is free. If anything asks you for payment, stop.
==============================================================================
