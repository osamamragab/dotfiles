{
  den.aspects.services.glance = {
    nixos = {
      config,
      host,
      ...
    }: {
      sops.templates.glance_env = {
        restartUnits = [config.systemd.services.glance.name];
        content = ''
          SHIORI_BASE_URL=${config.sops.placeholder.shiori_base_url}
          IMMICH_BASE_URL=${config.sops.placeholder.immich_base_url}
          JELLYFIN_BASE_URL=${config.sops.placeholder.jellyfin_base_url}
          COPYPARTY_BASE_URL=${config.sops.placeholder.copyparty_base_url}
          PAPERLESS_BASE_URL=${config.sops.placeholder.paperless_base_url}
          MINIFLUX_BASE_URL=${config.sops.placeholder.miniflux_base_url}
          MINIFLUX_API_TOKEN=${config.sops.placeholder.miniflux_api_token}
        '';
      };

      services.glance = {
        enable = true;
        openFirewall = false;
        environmentFile = config.sops.templates.glance_env.path;
        settings = {
          server = {
            host = "127.0.0.1";
            port = 8080;
          };
          pages = [
            {
              name = "Dashboard";
              columns = [
                {
                  size = "full";
                  widgets = [
                    {
                      type = "search";
                      autofocus = true;
                      search-engine = "duckduckgo";
                      new-tab = true;
                      placeholder = "Search";
                      bangs = [
                        {
                          title = "YouTube";
                          shortcut = "yt";
                          url = "https://www.youtube.com/results?search_query={QUERY}";
                        }
                        {
                          title = "GitHub";
                          shortcut = "gh";
                          url = "https://github.com/search?q={QUERY}&type=repositories";
                        }
                        {
                          title = "Nix packages";
                          shortcut = "nix";
                          url = "https://search.nixos.org/packages?query={QUERY}";
                        }
                        {
                          title = "Wikipedia";
                          shortcut = "wp";
                          url = "https://en.wikipedia.org/w/index.php?search={QUERY}";
                        }
                      ];
                    }
                    {
                      type = "monitor";
                      cache = "1m";
                      title = "Services";
                      sites = [
                        {
                          title = "Immich";
                          url = "\${IMMICH_BASE_URL}";
                          icon = "di:immich";
                        }
                        {
                          title = "Jellyfin";
                          url = "\${JELLYFIN_BASE_URL}";
                          icon = "di:jellyfin";
                        }
                        {
                          title = "Copyparty";
                          url = "\${COPYPARTY_BASE_URL}";
                          icon = "di:copyparty";
                        }
                        {
                          title = "Paperless";
                          url = "\${PAPERLESS_BASE_URL}";
                          icon = "di:paperless-ngx";
                        }
                        {
                          title = "Shiori";
                          url = "\${SHIORI_BASE_URL}";
                          icon = "di:shiori";
                        }
                        {
                          title = "Miniflux";
                          url = "\${MINIFLUX_BASE_URL}";
                          icon = "di:miniflux";
                        }
                      ];
                    }
                    {
                      type = "group";
                      widgets = [
                        {
                          type = "hacker-news";
                          limit = 15;
                          collapse-after = 5;
                        }
                        {
                          type = "lobsters";
                          sort-by = "hot";
                          limit = 15;
                          collapse-after = 5;
                        }
                      ];
                    }
                    {
                      type = "custom-api";
                      title = "Miniflux";
                      cache = "15m";
                      url = "\${MINIFLUX_BASE_URL}/v1/entries?limit=10&status=unread&order=published_at&direction=desc";
                      headers = {
                        X-Auth-Token = "\${MINIFLUX_API_TOKEN}";
                        Accept = "application/json";
                      };
                      template = ''
                        <ul class="list list-gap-10 collapsible-container" data-collapse-after="6">
                        {{ range .JSON.Array "entries" }}
                          <li>
                            <a class="size-h4 color-highlight block text-truncate" href="{{ .String "url" }}" target="_blank" rel="noreferrer">{{ .String "title" }}</a>
                            <ul class="list-horizontal-text">
                              <li>{{ .String "feed.title" }}</li>
                              <li><span {{ .String "published_at" | parseTime "rfc3339" | toRelativeTime }}></span></li>
                            </ul>
                          </li>
                        {{ end }}
                        </ul>
                      '';
                    }
                  ];
                }
                {
                  size = "small";
                  widgets = [
                    {
                      type = "calendar";
                      first-day-of-week = "saturday";
                    }
                    {
                      type = "weather";
                      location = host.settings.core.locale.location;
                      units = "metric";
                      hour-format = "24h";
                    }
                  ];
                }
              ];
            }
          ];
        };
      };
    };
  };
}
