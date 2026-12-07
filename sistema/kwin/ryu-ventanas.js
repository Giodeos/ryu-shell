const lista = [];
const actual = workspace.currentDesktop.x11DesktopNumber;
for (const w of workspace.windowList()) {
  if (!w.normalWindow || w.resourceClass == "quickshell") continue;
  const o = w.output.geometry;
  const g = w.frameGeometry;
  lista.push({
    id: w.internalId.toString(),
             titulo: w.caption,
             app: w.resourceClass,
             min: w.minimized,
             act: w.active,
             cur: actual,
             esc: w.desktops.length > 0 ? w.desktops[0].x11DesktopNumber : 0,
             x: g.x - o.x,
             y: g.y - o.y,
             an: g.width,
             al: g.height,
             pan: o.width,
             pal: o.height
  });
}
print("RYU_VENTANAS " + JSON.stringify(lista));
