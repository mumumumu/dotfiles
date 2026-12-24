// tmux-style prefix. keys.json opens this with ctrl-s; the next key runs a
// command and closes it. Resizing, moving tabs and stepping through spaces can
// be repeated while it stays open. Esc, ctrl-s again or an unknown key closes it.

import { View, div } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { run, props, closeOverlay, openOverlay, theme } from "herdr";

const REPEAT_MS = 800;

const ask = (title, detail, name) => () =>
  openOverlay({ mod: "confirm", kind: "dialog", width: 380, height: 170, props: { title, detail, command: { name, args: {} } } });
const cmd = (name, args) => () => run(name, args ?? {});

const KEYS = {
  c: cmd("tab.new"),
  n: cmd("tab.next"),
  p: cmd("tab.prev"),
  "ctrl-n": cmd("tab.next"),
  "ctrl-p": cmd("tab.prev"),
  ",": cmd("tab.rename"),
  "&": ask("Close this tab?", "Everything running in it will end.", "tab.close"),
  "%": cmd("pane.split", { direction: "right" }),
  "|": cmd("pane.split", { direction: "right" }),
  '"': cmd("pane.split", { direction: "down" }),
  _: cmd("pane.split", { direction: "down" }),
  x: ask("Close this pane?", "Whatever is running in it will end.", "pane.close"),
  z: cmd("pane.zoom"),
  "{": cmd("pane.swap", { direction: "left" }),
  "}": cmd("pane.swap", { direction: "right" }),
  S: cmd("mod.open", { name: "picker" }),
  t: cmd("mod.open", { name: "picker" }),
  w: cmd("mod.open", { name: "picker" }),
  $: cmd("space.rename"),
  N: cmd("space.new"),
  X: cmd("space.close"), // asks first by itself
  a: cmd("agent.next"),
  A: cmd("agent.prev"),
  b: cmd("layout.toggle", { id: "sidebar" }),
  d: cmd("window.close"),
  s: cmd("terminal.send_key", { keys: "ctrl-s" }),
  "/": cmd("terminal.search"),
  ":": cmd("app.palette"),
  "?": cmd("app.help"),
};
for (let i = 1; i <= 9; i++) KEYS[i] = cmd("tab.select", { index: i });

// These keep the prefix open, like tmux's bind -r.
const REPEAT = {
  "<": cmd("tab.move", { by: -1 }),
  ">": cmd("tab.move", { by: 1 }),
  "(": cmd("space.prev"),
  ")": cmd("space.next"),
};
for (const [key, direction] of [["h", "left"], ["j", "down"], ["k", "up"], ["l", "right"]]) {
  KEYS[key] = cmd("pane.go", { direction });
  KEYS[direction] = KEYS[key];
  KEYS[key.toUpperCase()] = cmd("pane.swap", { direction });
  REPEAT[`ctrl-${key}`] = cmd("pane.resize", { direction, px: 40 });
}

const HINTS = [
  ["c", "new tab"], ["n / p", "next / previous tab"], ["1-9", "go to tab"], [",", "rename tab"],
  ['% / "', "split right / down"], ["h j k l", "move between panes"], ["ctrl h j k l", "resize pane"], ["H J K L", "swap panes"],
  ["z", "zoom pane"], ["b", "show or hide sidebar"], ["a / A", "next / previous agent"], ["N / X", "new / close space"],
  ["x / &", "close pane / tab"], ["S", "go to a space or tab"], ["( / )", "previous / next space"], ["d", "close the window"], ["s", "send ctrl-s"],
];

export default class TmuxPrefix extends View {
  init(_props, cx) {
    this.handle = cx.focus_handle();
    this.handle.focus();
    this.presses = 0;
  }

  close() {
    closeOverlay(props().overlay);
  }

  press(e, cx) {
    if (["shift", "control", "alt", "platform", "function"].includes(e.key)) return;
    const typed = e.key_char && e.key_char.length === 1 ? e.key_char : e.key;
    const key = e.modifiers.control ? `ctrl-${e.key}` : typed;
    if (REPEAT[key]) {
      REPEAT[key]();
      const press = ++this.presses;
      // Changing space can hand the keyboard to its terminal; take it back.
      cx.timer.after(50, () => press === this.presses && this.handle.focus());
      cx.timer.after(REPEAT_MS, () => press === this.presses && this.close());
      return;
    }
    this.presses++;
    this.close();
    KEYS[key]?.();
  }

  render() {
    const t = theme();
    return v_flex()
      .id("tmux-prefix")
      .track_focus(this.handle)
      .on_key_down((e, cx) => {
        this.press(e, cx);
        cx.stop_propagation();
      })
      .size_full()
      .p(16)
      .gap(10)
      .bg(t.popover)
      .text_size(13)
      .child(div().font_semibold().text_color(t.foreground).child("Ctrl+S, then…"))
      .child(
        h_flex().flex_wrap().children(
          HINTS.map(([keys, what]) =>
            h_flex().w(260).h(28).gap(10).items_center()
              .child(div().w(90).text_color(t.accent).child(keys))
              .child(div().text_color(t.muted).child(what)),
          ),
        ),
      );
  }
}
