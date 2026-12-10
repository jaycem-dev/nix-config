from kitty.fast_data_types import Screen, get_options
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_tab_with_fade
from kitty.utils import color_as_int


def _draw_session_name(draw_data: DrawData, screen: Screen, tab: TabBarData) -> None:
    session_name = tab.session_name or tab.active_session_name
    if not session_name:
        return

    opts = get_options()
    primary = opts.color_table[4]

    saved_fg, saved_bg = screen.cursor.fg, screen.cursor.bg
    saved_bold, saved_italic = screen.cursor.bold, screen.cursor.italic

    screen.cursor.fg = as_rgb(color_as_int(primary))
    screen.cursor.bg = as_rgb(color_as_int(opts.background))
    screen.cursor.bold = True
    screen.cursor.italic = False
    screen.draw(f" {session_name} ")

    screen.cursor.fg, screen.cursor.bg = saved_fg, saved_bg
    screen.cursor.bold, screen.cursor.italic = saved_bold, saved_italic


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_tab_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    opts = get_options()
    default_bg = opts.background
    screen.color_profile.default_bg = default_bg
    draw_data = draw_data._replace(
        default_bg=default_bg,
        inactive_bg=default_bg,
        active_bg=opts.tab_bar_background or default_bg,
    )
    screen.cursor.bg = as_rgb(color_as_int(draw_data.tab_bg(tab)))

    if index == 1:
        start = screen.cursor.x
        _draw_session_name(draw_data, screen, tab)
        before = screen.cursor.x
        max_tab_length = max(1, max_tab_length - (before - start))

    return draw_tab_with_fade(
        draw_data,
        screen,
        tab,
        before,
        max_tab_length,
        index,
        is_last,
        extra_data,
    )
