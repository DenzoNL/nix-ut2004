{ lib }:

let
  # Import base settings
  baseSettings = import ../modules/ut2004-base-config.nix;

  # Helper function to generate config like the module does
  generateConfig = { settings ? {}, adminPassword ? "", adminPasswordFile ? null, webAdminPort ? 8080 }:
    let
      defaultSettings = {
        "Engine.GameReplicationInfo" = {
          ServerName = "UT2004 Server";
          ShortName = "UT2004 Server";
          AdminName = "Admin";
          AdminEmail = "";
          MessageOfTheDay = "Welcome to UT2004!";
        };
        "IpDrv.MasterServerLink" = {
          LANPort = 11777;
          LANServerPort = 10777;
          MasterServerList = "(Address=\"utmaster.openspy.net\",Port=28902)";
        };
        "UWeb.WebServer" = {
          ListenPort = webAdminPort;
        };
      };

      passwordSettings = lib.optionalAttrs (adminPassword != "" || adminPasswordFile != null) {
        "Engine.AccessControl" = {
          AdminPassword = if adminPasswordFile != null
            then "@PASSWORD_FROM_FILE@"
            else adminPassword;
        };
      };

      mergedSettings = lib.foldl' lib.recursiveUpdate {} [
        baseSettings
        defaultSettings
        settings
        passwordSettings
      ];
    in
      lib.generators.toINI { listsAsDuplicateKeys = true; } mergedSettings;

  # Test helper to check if a string contains a substring
  contains = needle: haystack: lib.hasInfix needle haystack;

  # Test helper to count occurrences of a substring
  countOccurrences = needle: haystack:
    let
      parts = lib.splitString needle haystack;
    in
      (lib.length parts) - 1;

  # Run all tests
  tests = {
    # Test 1: Basic config generation includes base settings
    testBaseSettings = {
      expr = let
        config = generateConfig {};
      in
        (contains "[Engine.Engine]" config) &&
        (contains "[Core.System]" config) &&
        (contains "NetworkDevice=IpDrv.TcpNetDriver" config);
      expected = true;
    };

    # Test 2: Default settings are included
    testDefaultSettings = {
      expr = let
        config = generateConfig {};
      in
        (contains "ServerName=UT2004 Server" config) &&
        (contains "MasterServerList=(Address=\"utmaster.openspy.net\",Port=28902)" config);
      expected = true;
    };

    # Test 3: User settings override defaults
    testUserOverride = {
      expr = let
        config = generateConfig {
          settings = {
            "Engine.GameReplicationInfo" = {
              ServerName = "My Custom Server";
            };
          };
        };
      in
        (contains "ServerName=My Custom Server" config) &&
        !(contains "ServerName=UT2004 Server" config);
      expected = true;
    };

    # Test 4: List values generate duplicate keys
    testListValues = {
      expr = let
        config = generateConfig {};
        pathsCount = countOccurrences "Paths=" config;
      in
        pathsCount >= 8; # Should have at least 8 Paths entries from baseSettings
      expected = true;
    };

    # Test 5: User can add to ServerPackages list
    testListOverride = {
      expr = let
        config = generateConfig {
          settings = {
            "Engine.GameEngine" = {
              ServerPackages = [ "Core" "Engine" "MyCustomPackage" ];
            };
          };
        };
      in
        # User's ServerPackages should replace the default list
        (contains "ServerPackages=Core" config) &&
        (contains "ServerPackages=Engine" config) &&
        (contains "ServerPackages=MyCustomPackage" config);
      expected = true;
    };

    # Test 6: Admin password is included when set
    testAdminPassword = {
      expr = let
        config = generateConfig {
          adminPassword = "secret123";
        };
      in
        (contains "[Engine.AccessControl]" config) &&
        (contains "AdminPassword=secret123" config);
      expected = true;
    };

    # Test 7: Admin password placeholder for file
    testAdminPasswordFile = {
      expr = let
        config = generateConfig {
          adminPasswordFile = "/path/to/file";
        };
      in
        (contains "AdminPassword=@PASSWORD_FROM_FILE@" config);
      expected = true;
    };

    # Test 8: Admin password appears only once
    testAdminPasswordNoduplication = {
      expr = let
        config = generateConfig {
          adminPassword = "secret123";
        };
        count = countOccurrences "AdminPassword=" config;
      in
        count == 1;
      expected = true;
    };

    # Test 9: WebAdmin port is configured
    testWebAdminPort = {
      expr = let
        config = generateConfig {
          webAdminPort = 9090;
        };
      in
        (contains "ListenPort=9090" config);
      expected = true;
    };

    # Test 10: WebAdmin port default is 8080
    testWebAdminPortDefault = {
      expr = let
        config = generateConfig {};
      in
        (contains "ListenPort=8080" config);
      expected = true;
    };

    # Test 11: Both user settings and admin password work together
    testCombinedSettings = {
      expr = let
        config = generateConfig {
          settings = {
            "Engine.GameReplicationInfo" = {
              ServerName = "Test Server";
              AdminName = "TestAdmin";
            };
          };
          adminPassword = "testpass";
        };
      in
        (contains "ServerName=Test Server" config) &&
        (contains "AdminName=TestAdmin" config) &&
        (contains "AdminPassword=testpass" config);
      expected = true;
    };

    # Test 12: Settings merge order (user > default > base)
    testMergeOrder = {
      expr = let
        config = generateConfig {
          settings = {
            "Engine.GameInfo" = {
              MaxPlayers = 32;
            };
          };
        };
      in
        # User setting should override base setting of 16
        (contains "MaxPlayers=32" config) &&
        !(contains "MaxPlayers=16" config);
      expected = true;
    };

    # Test 13: Empty settings generates valid config
    testEmptySettings = {
      expr = let
        config = generateConfig {};
      in
        (lib.isString config) &&
        (lib.stringLength config > 0) &&
        (contains "[Engine.Engine]" config);
      expected = true;
    };

    # Test 14: OpenSpy master server is configured by default
    testOpenSpyDefault = {
      expr = let
        config = generateConfig {};
      in
        contains "utmaster.openspy.net" config;
      expected = true;
    };
  };

in
  lib.runTests tests
