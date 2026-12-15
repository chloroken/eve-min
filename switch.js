var windows = workspace.windowList();
var target = null;

// find and activate the target
for (var i = 0; i < windows.length; ++i) {
  if (windows[i].internalId == "$TARGET") { target = windows[i]; break; }
}
if (target) {
  target.minimized = false;
  workspace.activeWindow = target;
  target.keepAbove = true;
}

// minimize every other EVE client (unless target is gone)
if (target) for (var i = 0; i < windows.length; ++i) {
  var w = windows[i];
  if (w !== target && w.resourceClass == "$CLASS" && w.captionNormal != "EVE Launcher") {
    w.minimized = true;
    w.keepAbove = false;
  }
}