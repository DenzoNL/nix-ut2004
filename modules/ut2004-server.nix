{ config, lib, pkgs, ... }:

with lib;

let
  cfg = config.services.ut2004-server;

  # Base engine configuration required for UT2004 server to run
  baseSettings = import ./ut2004-base-config.nix;

  # Default user-customizable settings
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
      ListenPort = cfg.webAdminPort;
    };
  };

  # Admin password settings (merged into config to avoid duplication on restart)
  # Note: AdminPassword belongs in Engine.AccessControl, not Engine.GameInfo
  passwordSettings = optionalAttrs (cfg.adminPassword != "" || cfg.adminPasswordFile != null) {
    "Engine.AccessControl" = {
      # Use placeholder if loading from file, will be replaced in preStart
      AdminPassword = if cfg.adminPasswordFile != null
        then "@PASSWORD_FROM_FILE@"
        else cfg.adminPassword;
    };
  };

  # Merge base settings, default settings, user settings, and password settings
  # Later settings take precedence over earlier ones
  mergedSettings = lib.foldl' lib.recursiveUpdate {} [
    baseSettings
    defaultSettings
    cfg.settings
    passwordSettings
  ];

  # Generate INI configuration from merged settings
  # listsAsDuplicateKeys allows multiple entries with the same key (e.g., Paths=../System/*.u, Paths=../Maps/*.ut2)
  serverConfig = lib.generators.toINI { listsAsDuplicateKeys = true; } mergedSettings;

in
{
  options.services.ut2004-server = {
    enable = mkEnableOption "Unreal Tournament 2004 dedicated server";

    package = mkOption {
      type = types.package;
      default = pkgs.ut2004-server;
      defaultText = literalExpression "pkgs.ut2004-server";
      description = "The UT2004 server package to use";
    };

    settings = mkOption {
      type = types.attrsOf (types.attrsOf (types.oneOf [ types.bool types.int types.str (types.listOf types.str) ]));
      default = {};
      example = literalExpression ''
        {
          "Engine.GameReplicationInfo" = {
            ServerName = "My UT2004 Server";
            AdminName = "Admin";
            AdminEmail = "admin@example.com";
            MessageOfTheDay = "Welcome!";
          };
          "Engine.GameInfo" = {
            bAllowBehindView = false;
            bAdminCanPause = true;
          };
          "Engine.GameEngine" = {
            ServerPackages = [ "Core" "Engine" "MyCustomPackage" ];
          };
        }
      '';
      description = ''
        Configuration written to UT2004.ini. This is an attribute set where
        each key is a section name and its value is an attribute set of
        key-value pairs for that section.

        Common sections:
        - Engine.GameReplicationInfo: Server identity (ServerName, AdminName, etc.)
        - Engine.GameInfo: Game rules and settings
        - IpDrv.TcpNetDriver: Network settings
        - IpDrv.MasterServerLink: Master server configuration (defaults to OpenSpy)

        Default values are provided for basic server identity settings and
        OpenSpy master server configuration (the original Epic Games master
        servers are no longer online).
      '';
    };

    port = mkOption {
      type = types.port;
      default = 7777;
      description = "The game port the server listens on";
    };

    queryPort = mkOption {
      type = types.port;
      default = 7778;
      description = "The query port for server browser";
    };

    webAdminPort = mkOption {
      type = types.port;
      default = 8080;
      description = "The web admin interface port";
    };

    gameType = mkOption {
      type = types.str;
      default = "XGame.xDeathMatch";
      example = "XGame.xCTFGame";
      description = ''
        The game type to run. Common options:
        - XGame.xDeathMatch (Deathmatch)
        - XGame.xTeamGame (Team Deathmatch)
        - XGame.xCTFGame (Capture the Flag)
        - XGame.xDoubleDom (Double Domination)
        - XGame.xBombingRun (Bombing Run)
        - Onslaught.ONSOnslaughtGame (Onslaught)
      '';
    };

    map = mkOption {
      type = types.str;
      default = "DM-Rankin";
      example = "CTF-FaceClassic";
      description = "The starting map for the server";
    };

    maxPlayers = mkOption {
      type = types.ints.positive;
      default = 16;
      description = "Maximum number of players allowed on the server";
    };

    adminPassword = mkOption {
      type = types.str;
      default = "";
      description = ''
        Admin password for the server. Warning: This will be stored in the Nix store.
        Consider using adminPasswordFile instead.
      '';
    };

    adminPasswordFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      example = "/run/secrets/ut2004-admin-password";
      description = ''
        Path to file containing the admin password.
        This is more secure than adminPassword as it won't be stored in the Nix store.
      '';
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to open the firewall for UT2004 game and query ports.
        This opens UDP ports for game traffic and server browser queries.
      '';
    };

    openWebAdmin = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to open the firewall for the web admin interface.
        Warning: The web admin interface provides full server control.
        Only enable this if you need remote web administration.
      '';
    };

    stateDir = mkOption {
      type = types.str;
      default = "/var/lib/ut2004-server";
      description = "Directory for server state and configuration files";
    };

    user = mkOption {
      type = types.str;
      default = "ut2004";
      description = "User account under which the server runs";
    };

    group = mkOption {
      type = types.str;
      default = "ut2004";
      description = "Group under which the server runs";
    };
  };

  config = mkIf cfg.enable {
    users.users.${cfg.user} = {
      isSystemUser = true;
      group = cfg.group;
      description = "UT2004 server user";
      home = cfg.stateDir;
    };

    users.groups.${cfg.group} = {};

    networking.firewall = mkMerge [
      (mkIf cfg.openFirewall {
        allowedUDPPorts = [ cfg.port cfg.queryPort ];
      })
      (mkIf cfg.openWebAdmin {
        allowedTCPPorts = [ cfg.webAdminPort ];
      })
    ];

    systemd.services.ut2004-server = {
      description = "Unreal Tournament 2004 Dedicated Server";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];

      serviceConfig = {
        Type = "simple";
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.stateDir;

        # Create state directory structure
        StateDirectory = "ut2004-server";
        StateDirectoryMode = "0750";

        # Security hardening
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        ReadWritePaths = [ cfg.stateDir ];

        # Process management
        KillMode = "mixed";
        KillSignal = "SIGTERM";
        TimeoutStopSec = "10s";

        # Restart behavior
        Restart = "on-failure";
        RestartSec = "10s";
      };

      preStart = ''
        # Create minimal directory structure for writable files only
        mkdir -p System Logs Save

        # Generate UT2004.ini from fully declarative configuration
        cat > System/UT2004.ini << 'EOF'
; UT2004 Server Configuration
; Generated by NixOS module from baseSettings, defaultSettings, and user settings
${serverConfig}
EOF

        # Replace password placeholder if using adminPasswordFile
        ${optionalString (cfg.adminPasswordFile != null) ''
          ADMIN_PASS=$(cat ${cfg.adminPasswordFile})
          sed -i "s/@PASSWORD_FROM_FILE@/$ADMIN_PASS/g" System/UT2004.ini
        ''}

        # Create symlinks to read-only game files from nix store
        for dir in Animations Maps Music Sounds Speech StaticMeshes Textures Web; do
          ln -sfn ${cfg.package}/ut2004/$dir $dir
        done

        # Symlink read-only System files, we'll override the ones we need
        for file in ${cfg.package}/ut2004/System/*; do
          filename=$(basename "$file")
          # Skip files that need to be writable
          # - UT2004.ini: We generate this from NixOS config
          # - Packages.md5: Server updates this with master server checksums
          if [[ "$filename" != "UT2004.ini" && "$filename" != "Packages.md5" ]]; then
            ln -sfn "$file" System/"$filename"
          fi
        done

        # Copy initial Packages.md5 if it doesn't exist yet
        # Files from nix store are read-only, so we need to make it writable
        if [[ ! -e System/Packages.md5 ]]; then
          cp ${cfg.package}/ut2004/System/Packages.md5 System/Packages.md5
        fi
        # Ensure it's always writable (in case it was read-only from previous deployment)
        chmod u+w System/Packages.md5
      '';

      script = ''
        cd System
        exec ./ucc-bin-linux-amd64 server \
          ${cfg.map}?game=${cfg.gameType}?MaxPlayers=${toString cfg.maxPlayers} \
          -nohomedir \
          -log=server.log \
          ini=UT2004.ini \
          port=${toString cfg.port} \
          queryport=${toString cfg.queryPort}
      '';
    };
  };

  meta.maintainers = [ ];
}
