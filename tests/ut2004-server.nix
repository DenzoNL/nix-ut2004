{ pkgs, ut2004-server }:

pkgs.testers.runNixOSTest {
  name = "ut2004-server-basic";

  nodes.machine = { ... }: {
    imports = [ ut2004-server.nixosModules.default ];

    services.ut2004-server = {
      enable = true;
      gameType = "XGame.xDeathMatch";
      map = "DM-Rankin";
      maxPlayers = 8;
      port = 7777;
      queryPort = 7778;
      adminPassword = "testpass123";

      settings = {
        "Engine.GameReplicationInfo" = {
          ServerName = "Test UT2004 Server";
          ShortName = "Test Server";
          AdminName = "TestAdmin";
          MessageOfTheDay = "Test server";
        };
      };
    };

    # Ensure we have enough resources for the test
    # UT2004 files are 2.7GB in nix store + 2.7GB copied to state dir + NixOS base (~5GB) = ~10GB minimum
    virtualisation.memorySize = 2048;
    virtualisation.cores = 2;
    virtualisation.diskSize = 32768;  # 32GB disk to ensure sufficient space
  };

  testScript = ''
    start_all()

    # Wait for the system to boot
    machine.wait_for_unit("multi-user.target")

    # Wait for the UT2004 server service to start
    machine.wait_for_unit("ut2004-server.service", timeout=60)

    # Give the server a few seconds to initialize
    machine.sleep(5)

    # Check that the service is active
    machine.succeed("systemctl is-active ut2004-server.service")

    # Check that the ut2004 user exists
    machine.succeed("id ut2004")

    # Check that the state directory exists
    machine.succeed("test -d /var/lib/ut2004-server")
    machine.succeed("test -d /var/lib/ut2004-server/System")

    # Check that the server process is running
    machine.succeed("pgrep -f ucc-bin")

    # Test that we can stop the service cleanly
    machine.succeed("systemctl stop ut2004-server.service")

    # Give the process more time to clean up - UT2004 server can take a while to shut down
    machine.sleep(5)

    # Verify the service is no longer active (this is what really matters)
    machine.fail("systemctl is-active ut2004-server.service")
  '';
}
