# Home Assistant add-ons

A single add-on repository for Home Assistant.

## Add-ons

- **[Pensine](pensine/)**: memory for assistants over MCP, with one account per Home Assistant user.
- **[Mail MCP](mailcp/)**: mail, calendars, tasks and contacts for AI assistants over MCP.
- **[Admin Panels](admin_panels/)**: lightweight launcher for admin web UIs, proxied through Home Assistant ingress.

## Add the repository

1. In Home Assistant, open **Settings > Add-ons > Add-on store**.
2. Open the menu (three dots, top right) and choose **Repositories**.
3. Add `https://github.com/WilliamFriconneau/ha-addons` and click **Add**.

Or use this button:
[![Add repository](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_addon/?repository_url=https%3A%2F%2Fgithub.com%2FWilliamFriconneau%2Fha-addons)

## Releases and sources

The Pensine and Mail MCP images download their released binaries from the releases of
[pensine-core](https://github.com/WilliamFriconneau/pensine-core) and
[mailcp](https://github.com/WilliamFriconneau/mailcp). Admin Panels is built from the sources in its folder
([ha-admin-panels](https://github.com/WilliamFriconneau/ha-admin-panels)).

## License

Each add-on folder keeps the license of its project (see the `LICENSE` file in each folder):
Pensine and Mail MCP are AGPL-3.0, Admin Panels is MIT.
