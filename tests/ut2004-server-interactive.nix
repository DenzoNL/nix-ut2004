{ pkgs, ut2004-server }:

# Interactive test for manually connecting to the UT2004 server
# Run with: nix build .#checks.x86_64-linux.ut2004-server-interactive.driverInteractive -o interactive
# Then: ./interactive/bin/nixos-test-driver
# Inside Python REPL: start_all()
# Server will be available at localhost:7777 (game) and localhost:7778 (query)

pkgs.testers.runNixOSTest {
  name = "ut2004-server-interactive";

  nodes.machine = { ... }: {
    imports = [ ut2004-server.nixosModules.default ];

    services.ut2004-server = {
      enable = true;
      gameType = "XGame.xDeathMatch";
      map = "DM-Rankin";
      maxPlayers = 16;
      port = 7777;
      queryPort = 7778;
      adminPassword = "admin123";

      # Open firewall for testing
      openFirewall = true;

      settings = {
        "Engine.GameReplicationInfo" = {
          ServerName = "NixOS UT2004 Interactive Test Server";
          ShortName = "NixOS Test";
          AdminName = "TestAdmin";
          MessageOfTheDay = "Interactive test server - connect to test!";
        };
      };
    };

    # Ensure we have enough resources for smooth gameplay
    virtualisation.memorySize = 2048;
    virtualisation.cores = 2;
    virtualisation.diskSize = 32768;  # 32GB disk to ensure sufficient space
  };

  # Interactive mode - no automatic assertions
  # Just start the server and wait for user to test
  testScript = ''
    start_all()

    print("=" * 60)
    print("UT2004 Server Interactive Test")
    print("=" * 60)
    print("")
    print("Waiting for the system to boot...")
    machine.wait_for_unit("multi-user.target")
    print("✓ System booted")

    print("")
    print("Waiting for UT2004 server to start...")
    machine.wait_for_unit("ut2004-server.service", timeout=60)
    print("✓ UT2004 server started")

    print("")
    print("Giving server time to initialize...")
    machine.sleep(5)
    print("✓ Server initialized")

    print("")
    print("Checking server status...")
    machine.succeed("systemctl is-active ut2004-server.service")
    print("✓ Service is active")

    print("")
    print("Checking server process...")
    machine.succeed("pgrep -f ucc-bin")
    print("✓ Server process running")

    print("")
    print("Checking port bindings...")
    port_info = machine.succeed("ss -ulnp | grep 777")
    print(port_info)
    print("✓ Ports are listening")

    print("")
    print("Getting VM IP address...")
    vm_ip = machine.succeed("ip -4 addr show eth0 | grep -oP '(?<=inet\\s)\\d+(\\.\\d+){3}'").strip()
    print(f"✓ VM IP: {vm_ip}")

    print("")
    print("=" * 60)
    print("SERVER IS READY!")
    print("=" * 60)
    print("")
    print("Connection Info:")
    print(f"  Address: {vm_ip}")
    print("  Port: 7777")
    print("  Map: DM-Rankin")
    print("  Game Type: Deathmatch")
    print("  Admin Password: admin123")
    print("")
    print("Connect your UT2004 client to the VM IP address above.")
    print("The VM should be reachable from your WSL2 host.")
    print("")
    print("Server logs:")
    print("  machine.succeed('tail -n 50 /var/lib/ut2004-server/System/server.log')")
    print("")
    print("Check generated config:")
    print("  machine.succeed('cat /var/lib/ut2004-server/System/UT2004.ini | head -100')")
    print("")
    print("To stop the test, use: Ctrl+D or exit()")
    print("=" * 60)
    print("")

    # Display server log tail
    print("Recent server logs:")
    print(machine.succeed("tail -n 20 /var/lib/ut2004-server/System/server.log || echo 'Log not available yet'"))

    # Keep the test running for interactive exploration
    machine.sleep(999999)
  '';

  interactive.nodes.machine = {};
}
