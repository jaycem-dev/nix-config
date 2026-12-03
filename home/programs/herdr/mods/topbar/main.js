import { View, div, svg } from "gpui-kit";
import { h_flex, ScrollHandle } from "gpui-base";
import { spaces, panes, agents, run, openOverlay, theme, window, layout, settings } from "herdr";

function find(node, id) {
    if (node?.id === id) return node;
    for (const child of node?.children ?? []) {
        const found = find(child, id);
        if (found) return found;
    }
    return null;
}

export default class Topbar extends View {
    init() {
        this.pressed = null;
        this.scroll = ScrollHandle.new();
    }

    render() {
        const t = theme();
        const radius = 0;
        const space = spaces().find((p) => p.active);
        const shown = space?.tabs ?? [];
        const active = shown.findIndex((tab) => tab.active);
        const selected = shown[active]?.id;
        if (selected !== this.selected || active !== this.selectedIndex) {
            this.selected = selected;
            this.selectedIndex = active;
            if (active >= 0) this.scroll.scroll_to_item(active);
        }

        const stop = (_e, cx) => cx.stop_propagation();
        const button = (id, label, action) =>
            div()
                .id(id)
                .size(26)
                .flex_none()
                .flex()
                .items_center()
                .justify_center()
                .rounded(radius)
                .text_color(t.dim)
                .hover((s) => s.bg(t.hover).text_color(t.foreground))
                .on_mouse_down("left", stop)
                .on_click(action)
                .child(label);

        const item = (c, i) => {
            const program =
                panes().find((p) => p.tab === c.id && p.program?.agent)?.program ??
                panes().find((p) => p.tab === c.id)?.program;
            const name = c.named ? c.name : (program?.name ?? "Terminal");
            const label = `${i + 1} ${name}${c.zoomed ? " Z" : ""}`;
            return h_flex()
                .id(`tab-${c.id}`)
                .h(29)
                .px(10)
                .gap(7)
                .rounded(radius)
                .items_center()
                .flex_none()
                .text_size(12.8)
                .when(i <= active, (el) =>
                    el.on_size_change((_size, cx) => {
                        this.scroll.scroll_to_item(active);
                        cx.notify();
                    }),
                )
                .border(1)
                .border_color(c.active ? t.border : t.chrome)
                .bg(c.active ? t.raised : t.chrome)
                .text_color(c.active ? t.foreground : t.muted)
                .hover((s) => s.bg(t.hover))
                .on_mouse_down("left", (e, cx) => {
                    cx.stop_propagation();
                    this.pressed = i;
                    if (e.click_count === 2) run("tab.rename", { id: c.id });
                })
                .on_mouse_up("left", () => {
                    const from = this.pressed;
                    this.pressed = null;
                    if (from !== null && from !== i)
                        run("tab.move", {
                            id: shown[from].id,
                            index: space.tabs.findIndex((x) => x.id === c.id) + 1,
                        });
                    else run("tab.select", { id: c.id });
                })
                .on_mouse_down("right", (_e, cx) => {
                    cx.stop_propagation();
                    openOverlay({
                        mod: "menu",
                        kind: "popup",
                        width: 200,
                        props: { tab: "tab", target: { id: c.id, space: space.id } },
                    });
                })
                .child(div().max_w(170).truncate().child(label))
                .when(c.status === "working", (el) =>
                    el.child(
                        svg("mods/workspace-chrome/spinner.svg")
                            .size(12)
                            .flex_none()
                            .text_color(t.working)
                            .spin(900),
                    ),
                )
                .when(c.status === "blocked" || c.status === "done", (el) =>
                    el.child(div().size(6).rounded(radius).bg(t[c.status])),
                );
        };

        const root = layout();
        const sidebar = find(root, "sidebar");
        const w = window();
        const lightsPadding =
            w?.platform === "macos" &&
            w.titlebar === "none" &&
            !w.fullscreen &&
            root?.traffic_lights
                ? Math.max(
                      10,
                      (root.traffic_lights[0] + 64) / settings().zoom -
                          (sidebar?.hidden ? 0 : (sidebar?.size?.px ?? 0)),
                  )
                : 10;

        const list = agents();
        const needs = list.filter((a) => a.status === "blocked").length;
        const statusLabel = (id, icon, text) =>
            h_flex()
                .id(id)
                .gap(6)
                .items_center()
                .flex_none()
                .text_size(11.8)
                .text_color(t.muted)
                .child(svg(`mods/workspace-chrome/${icon}.svg`).size(13))
                .child(div().max_w(160).truncate().child(text));

        return h_flex()
            .size_full()
            .min_w(0)
            .px(10)
            .pl(lightsPadding)
            .gap(8)
            .items_center()
            .bg(t.chrome)
            .border_b(1)
            .border_color(t.border)
            .on_mouse_up("left", () => {
                this.pressed = null;
            })
            .on_scroll_wheel((e) => {
                if (Math.abs(e.delta.y) >= 1) run(e.delta.y > 0 ? "tab.prev" : "tab.next");
            })
            .when(Boolean(space), (el) =>
                el.child(
                    div()
                        .id("space-title")
                        .flex_none()
                        .max_w(180)
                        .truncate()
                        .text_size(12.8)
                        .font_semibold()
                        .text_color(t.foreground)
                        .child(space.name),
                ),
            )
            .child(
                h_flex()
                    .id("tab-scroll")
                    .flex_1()
                    .min_w(0)
                    .h_full()
                    .items_center()
                    .gap(3)
                    .overflow_x_scrollbar()
                    .track_scroll(this.scroll)
                    .on_size_change((_size, cx) => {
                        if (active >= 0) {
                            this.scroll.scroll_to_item(active);
                            cx.notify();
                        }
                    })
                    .children(shown.map(item)),
            )
            .child(
                button("tab-new", "+", () =>
                    openOverlay({ mod: "new-menu", kind: "popup", width: 250, height: 512 }),
                ),
            )
            .child(
                h_flex()
                    .id("workspace-status")
                    .gap(12)
                    .items_center()
                    .flex_none()
                    .child(
                        statusLabel(
                            "status-machine",
                            space?.machine ? "server" : "monitor",
                            space?.machine ?? "This computer",
                        ),
                    )
                    .when(Boolean(space?.branch), (el) =>
                        el.child(statusLabel("status-branch", "branch", space.branch)),
                    )
                    .child(
                        h_flex()
                            .id("status-agents")
                            .gap(6)
                            .items_center()
                            .flex_none()
                            .text_size(11.8)
                            .text_color(t.muted)
                            .child(div().size(6).rounded(radius).bg(t.dim))
                            .child(`${list.length} agents`)
                            .when(needs > 0, (el) =>
                                el.child(div().text_color(t.blocked).child(`· ${needs} needs you`)),
                            ),
                    ),
            );
    }
}
