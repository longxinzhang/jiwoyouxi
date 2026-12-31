export interface YardInsets { top: number; bottom: number; left: number; right: number; }
export interface YardRect { x: number; y: number; width: number; height: number; }
export type YardCrease = YardRect;
function yardRect(x: number, y: number, width: number, height: number): YardRect {
  return { x: x, y: y, width: width, height: height };
}
export function yardUsesCreases(status: number): boolean {
  return status === 3 || status === 13 || status === 21 || status === 22 || status === 23;
}
export function yardPanes(width: number, height: number, insets: YardInsets, creases: YardCrease[]): YardRect[] {
  const safe = yardRect(Math.max(0, insets.left), Math.max(0, insets.top),
    Math.max(1, width - Math.max(0, insets.left) - Math.max(0, insets.right)),
    Math.max(1, height - Math.max(0, insets.top) - Math.max(0, insets.bottom)));
  let panes: YardRect[] = [safe];
  creases.forEach((fold: YardCrease) => {
    if (fold.width < 0 || fold.height < 0 || (fold.width === 0 && fold.height === 0)) { return; }
    const split: YardRect[] = [];
    panes.forEach((pane: YardRect) => {
      const left = Math.max(pane.x, fold.x);
      const top = Math.max(pane.y, fold.y);
      const right = Math.min(pane.x + pane.width, fold.x + Math.max(1, fold.width));
      const bottom = Math.min(pane.y + pane.height, fold.y + Math.max(1, fold.height));
      if (right <= left || bottom <= top) { split.push(pane); return; }
      if (right - left >= pane.width * .9 && bottom - top < pane.height) {
        if (top > pane.y) { split.push(yardRect(pane.x, pane.y, pane.width, top - pane.y)); }
        if (bottom < pane.y + pane.height) { split.push(yardRect(pane.x, bottom, pane.width, pane.y + pane.height - bottom)); }
      } else if (bottom - top >= pane.height * .9 && right - left < pane.width) {
        if (left > pane.x) { split.push(yardRect(pane.x, pane.y, left - pane.x, pane.height)); }
        if (right < pane.x + pane.width) { split.push(yardRect(right, pane.y, pane.x + pane.width - right, pane.height)); }
      } else { split.push(pane); }
    });
    if (split.length > 0) { panes = split; }
  });
  return panes;
}

export interface YardLayout {
  pane: YardRect;
  puzzle: YardRect;
  rail: YardRect;
  album: YardRect;
  wide: boolean;
  small: boolean;
  content: number;
  gap: number;
  goal: number;
  controls: number;
}

function square(r: YardRect, limit: number): YardRect {
  const w = Math.floor(Math.min(limit, r.width - 24, r.height - 24));
  return yardRect(r.x + (r.width - w) / 2, r.y + (r.height - w) / 2, w, w);
}

export function arrange(width: number, height: number, insets: YardInsets, folds: YardCrease[] = []): YardLayout {
  const panes = yardPanes(width, height, insets, folds);
  const eligible = panes.filter((p: YardRect) => p.width >= 250 && p.height >= 230);
  const usable = eligible.length === 0 ? panes : eligible;
  let panel = usable[0];
  usable.forEach((r: YardRect) => {
    if (r.width * r.height > panel.width * panel.height) {
      panel = r;
    }
  });
  const small = eligible.length === 0;
  const spare = eligible.find((r: YardRect) =>
    r !== panel && r.width >= 282 && r.height >= 292 && Math.min(panel.width, panel.height) >= 280);
  const triptych = eligible.length === 3 && eligible.every((p: YardRect) => p.height >= 322 && p.width >= 258);
  const wide = triptych || spare !== undefined || (panel.width >= 650 && (panel.width >= panel.height * .94 || panel.width >= 900));
  let album = yardRect(0, 0, 0, 0);
  let rail = panel;
  let play = panel;
  let gap = Math.max(8, Math.min(22, Math.floor((panel.height - 660) / 6)));
  let goal = panel.width < 330 || wide ? 126 : 108;
  let controls = 148;
  let content = 0;
  if (wide) {
    if (triptych) {
      // In a three-panel posture keep all three areas useful, each clear of the two hinge bands.
      const horizontal = eligible.every((p: YardRect) => Math.abs(p.y - eligible[0].y) < 1);
      const ordered = eligible.slice().sort((a: YardRect,b: YardRect) => horizontal ? a.x-b.x : a.y-b.y);
      album = ordered[0];
      play = ordered[1];
      rail = ordered[2];
      panel = play;
    } else if (spare !== undefined) {
      // A book hinge keeps actions on the right. A tabletop hinge puts them below the board.
      const vertical = Math.abs(panel.x - spare.x) > Math.abs(panel.y - spare.y);
      const earlier = vertical ? panel.x < spare.x : panel.y < spare.y;
      if (earlier || panel.width < 282 || panel.height < 292) {
        rail = spare;
      } else {
        play = spare;
      }
    } else {
      const side = Math.min(420, Math.max(288, Math.floor(panel.width * .40)));
      const board = Math.min(684, panel.width - side - 26, Math.max(248, panel.height - 16));
      const start = panel.x + (panel.width - side - board - 12) / 2;
      play = yardRect(start, panel.y, board, panel.height);
      rail = yardRect(start + board + 12, panel.y, side, panel.height);
    }
    gap = Math.max(6, Math.min(30, Math.floor((rail.height - 338) / 4)));
    if (rail.height < 360) {
      goal = rail.width > 404 ? 94 : 104;
      controls = 132;
      gap = 5;
    }
    content = 54 + goal + controls + gap*2 + 8;
    play = square(play, 650);
  } else {
    const available = Math.min(560, Math.max(1, panel.width - 28));
    const fixed = 54 + goal + controls + gap*3 + 12;
    const board = Math.min(available, Math.max(244, panel.height - fixed));
    content = fixed + board;
    // In portrait the board lives inside the same vertical scroll as the controls.
    play = yardRect((panel.width - board)/2, 54 + goal + gap*2 + 6, board, board);
  }
  return { pane: panel, puzzle: play, rail: rail, album: album, wide: wide, small: small, content: content,
    gap: gap, goal: goal, controls: controls };
}

// Fold rectangles can use native display axes even when an app window has rotated.
// Normalize in screen pixels before applying the window origin and the vp scale.
export function orientBands(input: YardCrease[], rotation: number, width: number, height: number,
  status: number): YardCrease[] {
  const result: YardCrease[] = [];
  input.forEach((f: YardCrease) => {
    const nativeSpan = f.width >= f.height ? height : width;
    const currentSpan = f.width >= f.height ? width : height;
    const span = Math.max(f.width, f.height);
    // A crease can extend past the physical edge (for example 2496px on a 2210px panel).
    // Only preserve a pre-rotated rectangle when its span really matches the reported screen.
    const aligned = Math.abs(span - currentSpan) <= 2 && Math.abs(span - nativeSpan) > 2;
    if ((rotation === 1 || rotation === 3) && !aligned) {
      if (rotation === 3) {
        result.push(yardRect(f.y, height - f.x - f.width, f.height, f.width));
      } else {
        result.push(yardRect(width - f.y - f.height, f.x, f.height, f.width));
      }
    } else if (rotation === 2) {
      result.push(yardRect(width - f.x - f.width, height - f.y - f.height, f.width, f.height));
    } else {
      result.push(f);
    }
  });
  // Some two-hinge displays report just the first band in the double tabletop posture.
  if (status === 23 && result.length === 1) {
    const f = result[0];
    if (f.height >= height*.9 && f.width < width*.12) {
      result.push(yardRect(width-f.x-f.width, f.y, f.width, f.height));
    } else if (f.width >= width*.9 && f.height < height*.12) {
      result.push(yardRect(f.x, height-f.y-f.height, f.width, f.height));
    }
  }
  return result;
}
