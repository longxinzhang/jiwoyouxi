import { YardRect } from '../../oddYard/ui/YardLayout';

export interface PanelBounds {
  x: number;
  y: number;
  width: number;
  height: number;
  padding: number;
  gap: number;
  heading: number;
  summary: number;
  details: number;
}

// Reserve space for all primary controls before considering supplementary text.
// The underlying game is never used as a scroll container for the dialog.
export function panelBounds(pane: YardRect, details: boolean, contentHeight: number = 260): PanelBounds {
  const tiny = pane.height < 270;
  const roomy = pane.height >= 390;
  const padding = tiny ? 9 : roomy ? 20 : 14;
  const gap = tiny ? 5 : roomy ? 13 : 8;
  const heading = tiny ? 42 : roomy ? 62 : 50;
  const summary = roomy && !details ? 44 : 0;
  const width = Math.min(404, pane.width - (pane.width >= 320 ? 36 : 20));
  const controls = heading + 2*padding + (details ? 48 + gap * 2 :
    48 + 48 + 44 + 3*gap + (summary ? gap + summary : 0));
  const extra = details ? Math.min(Math.max(80, Math.ceil(contentHeight)), 405, pane.height - (tiny ? 16 : 32) - controls) : 0;
  const height = controls + extra;
  return {
    width: width, height: height, x: pane.x + (pane.width - width) / 2,
    y: pane.y + Math.floor((pane.height - height) * .43), padding: padding,
    heading: heading, gap: gap, summary: summary, details: extra
  };
}
