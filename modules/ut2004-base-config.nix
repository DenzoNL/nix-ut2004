# Base engine configuration required for UT2004 server to run
# This contains minimal settings needed by the Unreal Engine
# User-facing settings are in the main module's defaultSettings
{
  "URL" = {
    Protocol = "ut2004";
    ProtocolDescription = "Unreal Protocol";
    Name = "Player";
    Map = "Index.ut2";
    LocalMap = "NvidiaLogo.ut2";
    NetBrowseMap = "Entry.ut2";
    Host = "";
    Portal = "";
    MapExt = "ut2";
    EXEName = "UT2004.exe";
    SaveExt = "usa";
    Port = 7777;
    Class = "Engine.Pawn";
    Character = "Gorge";
  };

  "FirstRun" = {
    FirstRun = 0;
  };

  "Engine.Engine" = {
    RenderDevice = "Engine.NullRenderDevice";
    AudioDevice = "ALAudio.ALAudioSubsystem";
    NetworkDevice = "IpDrv.TcpNetDriver";
    DemoRecordingDevice = "Engine.DemoRecDriver";
    Console = "XInterface.ExtendedConsole";
    GUIController = "GUI2K4.UT2K4GUIController";
    StreamPlayer = "Engine.StreamInteraction";
    Language = "int";
    Product = "UT2004";
    GameEngine = "Engine.GameEngine";
    EditorEngine = "Editor.EditorEngine";
    DefaultGame = "XGame.XDeathmatch";
    DefaultServerGame = "XGame.XDeathmatch";
    ViewportManager = "WinDrv.WindowsClient";
    Render = "Render.Render";
    Input = "Engine.Input";
    Canvas = "Engine.Canvas";
    DetectedVideoMemory = 0;
    ServerReadsStdin = false;
  };

  "Core.System" = {
    PurgeCacheDays = 30;
    SavePath = "../Save";
    CachePath = "../Cache";
    CacheExt = ".uxx";
    CacheRecordPath = "../System/*.ucl";
    MusicPath = "../Music";
    SpeechPath = "../Speech";
    Paths = [
      "../System/*.u"
      "../Maps/*.ut2"
      "../Textures/*.utx"
      "../Sounds/*.uax"
      "../Music/*.umx"
      "../StaticMeshes/*.usx"
      "../Animations/*.ukx"
      "../Saves/*.uvx"
    ];
    Suppress = [
      "DevLoad" "DevSave" "DevNetTraffic" "DevGarbage" "DevKill"
      "DevReplace" "DevCompile" "DevBind" "DevBsp" "DevNet"
      "DevKarma" "RecordCache" "MapVoteDebug" "Init" "MapVote"
      "VoiceChat" "ChatManager" "Timer" "DevLIPSinc"
    ];
  };

  "Engine.GameEngine" = {
    CacheSizeMegs = 32;
    UseSound = true;
    VoIPAllowVAD = false;
    ServerActors = [ "IpDrv.MasterServerUplink" "UWeb.WebServer" ];
    ServerPackages = [
      "Core" "Engine" "Fire" "Editor" "IpDrv" "UWeb" "GamePlay"
      "UnrealGame" "XEffects" "XPickups" "XGame" "XWeapons" "XInterface"
      "Vehicles" "TeamSymbols_UT2003" "TeamSymbols_UT2004" "BonusPack"
      "SkaarjPack_rc" "SkaarjPack" "UTClassic" "UT2k4Assault"
      "Onslaught" "GUI2K4" "UT2k4AssaultFull" "OnslaughtFull"
      "OnslaughtBP" "xVoting"
    ];
    UseStaticMeshBatching = true;
    ColorHighDetailMeshes = false;
    ColorSlowCollisionMeshes = false;
    ColorNoCollisionMeshes = false;
    ColorWorldTextures = false;
    ColorPlayerAndWeaponTextures = false;
    ColorInterfaceTextures = false;
    MainMenuClass = "GUI2K4.UT2K4MainMenu";
    ConnectingMenuClass = "GUI2K4.UT2K4ServerLoading";
    DisconnectMenuClass = "GUI2K4.UT2K4DisconnectOptionPage";
    LoadingClass = "GUI2K4.UT2K4SP_LadderLoading";
    SinglePlayerMenuClass = "GUI2K4.UT2K4SP_Main";
  };

  "ALAudio.ALAudioSubsystem" = {
    UseEAX = false;
    Use3DSound = false;
    UseDefaultDriver = true;
    CompatibilityMode = false;
    MaxEAXVersion = 255;
    UsePrecache = true;
    ReverseStereo = false;
    Channels = 32;
    MusicVolume = 0.10000;
    AmbientVolume = 0.500000;
    SoundVolume = 0.30000;
    VoiceVolume = 4.000000;
    VolumeScaleRec = 0.100000;
    DopplerFactor = 1.0;
    Rolloff = 0.5;
    TimeBetweenHWUpdates = 15;
    DisablePitch = false;
    LowQualitySound = false;
    UseVoIP = true;
    UseVAD = false;
    UseSpatializedVoice = false;
    SpatializedVoiceRadius = 100000;
    EnhancedDenoiser = false;
    LocalZOffset = 0.0;
  };

  "IpDrv.TcpNetDriver" = {
    AllowDownloads = true;
    ConnectionTimeout = 20.0;
    InitialConnectTimeout = 200.0;
    AckTimeout = 1.0;
    KeepAliveTime = 0.2;
    MaxClientRate = 15000;
    MaxInternetClientRate = 10000;
    SimLatency = 0;
    RelevantTimeout = 5.0;
    SpawnPrioritySeconds = 1.0;
    ServerTravelPause = 4.0;
    NetServerMaxTickRate = 20;
    LanServerMaxTickRate = 35;
    DownloadManagers = [ "IpDrv.HTTPDownload" "Engine.ChannelDownload" ];
    AllowPlayerPortUnreach = false;
    LogPortUnreach = false;
    MaxConnPerIPPerMinute = 5;
    LogMaxConnPerIPPerMin = false;
  };

  "IpServer.UdpServerQuery" = {
    GameName = "ut2";
  };

  "IpDrv.MasterServerUplink" = {
    DoUplink = true;
    UplinkToGamespy = true;
    SendStats = true;
    ServerBehindNAT = false;
  };

  "IpDrv.HTTPDownload" = {
    RedirectToURL = "";
    ProxyServerHost = "";
    ProxyServerPort = 3128;
    UseCompression = true;
  };

  "Engine.DemoRecDriver" = {
    AllowDownloads = true;
    DemoSpectatorClass = "UnrealGame.DemoRecSpectator";
    MaxClientRate = 25000;
    ConnectionTimeout = 15.0;
    InitialConnectTimeout = 200.0;
    AckTimeout = 1.0;
    KeepAliveTime = 1.0;
    SimLatency = 0;
    RelevantTimeout = 5.0;
    SpawnPrioritySeconds = 1.0;
    ServerTravelPause = 4.0;
    NetServerMaxTickRate = 30;
    LanServerMaxTickRate = 30;
  };

  "Engine.NullRenderDevice" = {
    DetailTextures = true;
    HighDetailActors = true;
    SuperHighDetailActors = true;
    UsePrecaching = true;
    UseCompressedLightmaps = true;
    UseStencil = false;
  };

  "UWeb.WebServer" = {
    "Applications[0]" = "xWebAdmin.UTServerAdmin";
    "ApplicationPaths[0]" = "/ServerAdmin";
    "Applications[1]" = "xWebAdmin.UTImageServer";
    "ApplicationPaths[1]" = "/images";
    bEnabled = false;
    ListenPort = 80;
  };

  "Engine.Console" = {
    ConsoleHotKey = 9;
    TimePerTitle = 30.0;
    TimePerDemo = 60.0;
    TimePerSoak = 3600.0;
    TimeTooIdle = 60.0;
  };

  "Engine.AccessControl" = {
    AdminPassword = "";
    GamePassword = "";
    bBanByID = true;
  };

  "Engine.GameInfo" = {
    GoreLevel = 2;
    MaxSpectators = 2;
    MaxPlayers = 16;
    AutoAim = 1.000000;
    GameSpeed = 1.000000;
    bChangeLevels = true;
    bStartUpLocked = false;
    bNoBots = false;
    bAttractAlwaysFirstPerson = false;
    NumMusicFiles = 13;
    bEnableStatLogging = false;
    HUDType = "Engine.Hud";
    MaxLives = 0;
    TimeLimit = 0;
    GoalScore = 0;
    GameStatsClass = "IpDrv.MasterServerGameStats";
    SecurityClass = "UnrealGame.UnrealSecurity";
    AccessControlClass = "Engine.AccessControl";
    VotingHandlerType = "xVoting.xVotingHandler";
    MaxIdleTime = "+0.0";
  };

  "Engine.LevelInfo" = {
    PhysicsDetailLevel = "PDL_Medium";
    MeshLODDetailLevel = "MDL_Medium";
    bLowSoundDetail = false;
    DecalStayScale = 1.0;
    bNeverPrecache = false;
    TimeMarginSlack = 1.35;
    MaxClientFrameRate = "+90.0";
  };

  "XInterface.ExtendedConsole" = {
    ConsoleHotKey = 192;
    NeedPasswordMenuClass = "GUI2K4.UT2K4GetPassword";
    bSpeechMenuUseMouseWheel = true;
    bSpeechMenuUseLetters = false;
    SMOriginX = 0.01;
    SMOriginY = 0.3;
    MusicManagerClassName = "GUI2K4.StreamPlayer";
  };
}
