//! About: the app and this build (its version, permissions and the notes of
//! what it changed), then where to find help. A page of its own in the
//! navigation, after Settings.
mod update_check;

use super::*;
use crate::frontend::widgets::{ToastKind, Tone, service_connected};
pub(in crate::frontend) use update_check::UpdateCheck;

/// The column's width, as the settings page's content.
const CONTENT: f32 = 780.;
/// The narrowest the description between the mark and the actions gets
/// (at the default font size) before the hero stacks them.
const DESCRIPTION: f32 = 200.;

/// Figures that keep their width (`tnum`).
fn tabular() -> FontFeatures {
    FontFeatures(Arc::new(vec![("tnum".into(), 1)]))
}

impl Desktop {
    /// About asks once on arrival whether the privileged service is
    /// connected (the overview says so) and where the updater is (for
    /// Check for updates): the updater tells only of changes.
    pub(in crate::frontend) fn poll_about(&mut self, window: &mut Window, cx: &mut Context<Self>) {
        let epoch = self.nav.page_epoch;
        if self.nav.about_epoch != Some(epoch) {
            self.nav.about_epoch = Some(epoch);
            self.request(
                crate::app_command::AppCommand::PrivilegedServiceStatus,
                Some(Answer::Privilege),
                crate::app_command::RequestMeta::default(),
                window,
                cx,
            );
            self.request(
                crate::app_command::AppCommand::UpdateStatus,
                Some(Answer::Updates),
                crate::app_command::RequestMeta::default(),
                window,
                cx,
            );
        }
    }

    /// Check for updates, under What's new. While the updater checks, a
    /// spinner takes the place of its icon, so the button keeps its width.
    /// None in a build that does not check (a development build).
    fn about_check_update(&self, _cx: &mut Context<Self>) -> Option<AnyElement> {
        None
    }

    /// The width of the hero's column of actions: its widest button, each
    /// its text with its padding and border, and Check for updates (`check`:
    /// shown) its icon and the gap after it too.
    fn about_actions_width(&self, check: bool, window: &Window, cx: &App) -> Pixels {
        let size = theme::font(13.);
        let button =
            |key: &str| theme::text_width(&label(key), size, window, cx).ceil() + px(2. * 12. + 2.);
        let widest = button("settings.about.whatsNew").max(button("settings.about.quit"));
        if check {
            widest.max(button("settings.update.check") + px(16. + 6.))
        } else {
            widest
        }
    }

    pub(in crate::frontend) fn about_view(
        &mut self,
        window: &mut Window,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let side_width = if self.navigation_at_top(window) {
            0.
        } else {
            self.visible_side_nav_width(window)
        };
        let width = f32::from(window.viewport_size().width) - side_width;
        let p = self.nav.palette;
        let stretch = bounce::Stretch::inside();
        let scroll = self.nav.about_scroll.clone();
        div()
            .size_full()
            .min_h_0()
            .px(px(12.))
            .child(bounce::bouncing(
                "about-bounce",
                &scroll,
                div()
                    .id("about-content")
                    .size_full()
                    .overflow_y_scroll()
                    .track_scroll(&scroll)
                    .flex()
                    .items_start()
                    .justify_center()
                    // The gutter is kept (`scrollbar-gutter: stable`).
                    .pr(px(scrollbar::SIZE))
                    .child(
                        div()
                            .w_full()
                            .max_w(px(CONTENT))
                            .min_w_0()
                            .pt(px(4.))
                            .pb(px(32.))
                            .child(self.about_overview(width, window, cx)),
                    )
                    .child(
                        scrollbar::scrollbar("about-scrollbar", &scroll, p.dark)
                            .stretch(stretch.clone()),
                    ),
                &stretch,
            ))
            .into_any_element()
    }

    /// The app and this build, then where to find help.
    fn about_overview(
        &mut self,
        width: f32,
        window: &Window,
        cx: &mut Context<Self>,
    ) -> AnyElement {
        let p = self.nav.palette;
        let content = (width - 24. - scrollbar::SIZE).min(CONTENT);
        let check = self.about_check_update(cx);
        // The actions grow with the font and the language. Stack before they
        // squeeze the description into a narrow column: the row holds the
        // hero's padding and border, the mark, two gaps, the description
        // and the column of actions.
        let row = px(2. * 20. + 2. + hundred::ABOUT_SIZE + 2. * 20.)
            + theme::font(DESCRIPTION)
            + self.about_actions_width(check.is_some(), window, cx);
        let narrow = px(content) < row;
        let connected = self.held.privilege.get().is_some_and(service_connected);
        let line = |text: String| {
            div()
                .mt(px(2.))
                .text_size(theme::font(12.))
                .text_color(p.muted)
                .child(text)
        };
        let hero = div()
            .id("setting-about")
            .mt(px(6.))
            .flex()
            .items_center()
            .when(narrow, |d| d.flex_col().items_stretch())
            .gap(px(20.))
            .min_h(px(112.))
            .px(px(20.))
            .py(px(16.))
            .border_1()
            .border_color(p.stroke)
            .rounded(px(8.))
            .bg(p.layer);
        // The hundred dots: drawn by their own layer (`hundred`).
        let mark = hundred::placeholder(self.perf.hundred_place.clone(), self.nav.page_epoch);
        let details = div()
            .when(!narrow, |d| d.flex_1())
            .min_w_0()
            .flex()
            .flex_col()
            .child(
                div()
                    .flex()
                    .flex_wrap()
                    .items_baseline()
                    .gap_x(px(10.))
                    .child(
                        div()
                            .font_family(theme::display_font())
                            .text_size(theme::font(24.))
                            .font_weight(theme::LABEL_WEIGHT)
                            .child(argus_app::config::product_name()),
                    )
                    .child(
                        div()
                            .text_size(theme::font(13.))
                            .text_color(p.muted)
                            .font_features(tabular())
                            .child(format!("{} · {}", self.shown_version(), self.build_label())),
                    ),
            )
            .child(
                div()
                    .mt(px(4.))
                    .text_size(theme::font(13.))
                    .child(label("settings.about.tagline")),
            )
            .child(line(label(if self.held.info.elevated {
                "settings.about.admin"
            } else if connected {
                "settings.about.service"
            } else {
                "settings.about.standard"
            })))
            .child(line(format!("© 2026 {}", env!("CARGO_PKG_AUTHORS"))));
        let hero = if narrow {
            hero.child(details).child(mark)
        } else {
            hero.child(mark).child(details)
        };
        // Beside the description, the actions stand one above another, as
        // wide as the widest; under it, side by side.
        let hero = hero.child(
            div()
                .flex_shrink_0()
                .flex()
                .gap(px(8.))
                .when(narrow, |d| d.flex_wrap())
                .when(!narrow, |d| d.flex_col().items_stretch())
                .children(check)
                .child(
                    self.btn(
                        "about-quit",
                        label("settings.about.quit"),
                        None,
                        Tone::Plain,
                    )
                    .on_click(cx.listener(|this, _, window, cx| {
                        this.request(
                            crate::app_command::AppCommand::Quit,
                            None,
                            crate::app_command::RequestMeta::default(),
                            window,
                            cx,
                        )
                    })),
                ),
        );
        let mut cards = Vec::new();
        cards.push(
            self.setting_text(
                "diagnostics",
                "DocumentIcon",
                "settings.about.diagnostics.title",
                "settings.about.diagnostics.desc",
                vec![
                    self.btn(
                        "copy-diagnostics",
                        label("settings.about.diagnostics.copy"),
                        Some("CopyIcon"),
                        Tone::Plain,
                    )
                    .on_click(cx.listener(|this, _, window, cx| {
                        let summary = this.diagnostic_summary(window, cx);
                        if this.options.fixture.is_some() {
                            // Fixture input must not overwrite the user's clipboard.
                            this.trace.diagnostic_copy = Some(summary);
                        } else {
                            cx.write_to_clipboard(ClipboardItem::new_string(summary));
                        }
                        this.notify_toast_for(
                            ToastKind::Success,
                            tr!(
                                "actions.copied",
                                what = label("settings.about.diagnostics.title")
                            ),
                            1800,
                        );
                        cx.notify();
                    }))
                    .into_any_element(),
                ],
            )
            .element,
        );
        if self.portable() {
            cards.push(
                self.setting_text(
                    "portableCleanup",
                    "TrashIcon",
                    "settings.portableCleanup.title",
                    "settings.portableCleanup.desc",
                    vec![
                        self.btn(
                            "about-portable-cleanup",
                            label("settings.portableCleanup.open"),
                            None,
                            Tone::Plain,
                        )
                        .on_click(
                            cx.listener(|this, _, window, cx| {
                                this.open_portable_cleanup(window, cx)
                            }),
                        )
                        .into_any_element(),
                    ],
                )
                .element,
            );
        }
        cards.push(
            self.setting_text(
                "onboarding",
                "SparkleIcon",
                "settings.about.onboarding.title",
                "settings.about.onboarding.desc",
                vec![
                    self.btn(
                        "onboarding",
                        label("settings.about.onboarding.open"),
                        None,
                        Tone::Plain,
                    )
                    .on_click(cx.listener(|this, _, window, cx| {
                        this.open_dialog("onboarding", json!({"step":0}), window, cx)
                    }))
                    .into_any_element(),
                ],
            )
            .element,
        );
        for (id, key, desc) in [
            (
                "license",
                "settings.about.license.view",
                Some("settings.about.license.desc"),
            ),
            ("notices", "settings.about.notices.view", None),
        ] {
            cards.push(self.setting(
                id,
                self.glyph("DocumentIcon"),
                label(&format!("settings.about.{id}.title")),
                desc.map(|d| label(d).into_any_element()),
                None,
                vec![
                    self.btn(id, label(key), None, Tone::Plain)
                        .on_click(cx.listener(move |this, _, window, cx| {
                            this.open_dialog(id, json!({}), window, cx)
                        }))
                        .into_any_element(),
                ],
            ));
        }
        cards.push(
            self.setting_text(
                "log",
                "StorageIcon",
                "settings.about.log.title",
                "settings.about.log.desc",
                vec![
                    self.btn("log", label("settings.about.log.open"), None, Tone::Plain)
                        .on_click(cx.listener(|this, _, window, cx| {
                            this.request(
                                crate::app_command::AppCommand::OpenLogDir,
                                None,
                                crate::app_command::RequestMeta::default(),
                                window,
                                cx,
                            )
                        }))
                        .into_any_element(),
                ],
            )
            .element,
        );
        div()
            .flex()
            .flex_col()
            .flex_shrink_0()
            .gap(px(4.))
            .child(hero)
            .child(
                div()
                    .mt(px(24.))
                    .mb(px(6.))
                    .text_size(theme::font(14.))
                    .font_weight(theme::LABEL_WEIGHT)
                    .child(label("settings.about.support")),
            )
            .children(cards)
            .into_any_element()
    }
}
