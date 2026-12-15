{
  flake.modules.nixos.marigold =
    { config, ... }:
    let
      mkWifi =
        {
          cname,
          ssid,
          pass,
          extraWifi ? { },
        }:
        {
          connection = {
            id = "$" + cname;
            type = "wifi";
          };
          wifi = {
            mode = "infrastructure";
            ssid = "$" + ssid;
          }
          // extraWifi;
          wifi-security = {
            auth-alg = "open";
            key-mgmt = "wpa-psk";
            psk = "$" + pass;
          };
          ipv4.method = "auto";
          ipv6.method = "auto";
        };
    in
    {
      networking.hostName = "marigold";

      networking.networkmanager = {
        enable = true;
        ensureProfiles.environmentFiles = [
          config.sops.secrets."wifi/home".path
          config.sops.secrets."wifi/bg1004".path
        ];
        ensureProfiles.profiles = {
          home = mkWifi {
            cname = "HOME_CNAME";
            ssid = "HOME_SSID";
            pass = "HOME_PASS";
            # 2026-12-15: pinned to the second AP's 5 GHz radio. The nearest AP (0C:EA:14:39:C3:23/24) accepts
            # marigold's association on either radio but passes no traffic, and roaming to it (strongest signal)
            # took marigold offline (03:00 outage; 453 reassociations in one boot). Power save off. Remove the
            # pin when marigold is on ethernet or that AP is fixed.
            extraWifi = {
              bssid = "8C:30:66:80:51:0A";
              band = "a";
              powersave = 2;
            };
          };
          bg1004 = mkWifi {
            cname = "BG1004_NAME";
            ssid = "BG1004_SSID";
            pass = "BG1004_PASS";
          };
        };
      };

      networking.interfaces.eno1.wakeOnLan = {
        enable = true;
        policy = [ "magic" ];
      };

      networking.firewall.enable = false;

    };
}
