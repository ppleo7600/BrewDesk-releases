import CoreGraphics
let all = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as! [[String: Any]]
for w in all where (w["kCGWindowOwnerName"] as? String) == "BrewDesk" {
  let b = w["kCGWindowBounds"] as! [String: Any]
  let h = b["Height"] as! Double
  if h > 100 { print("window size=\(b["Width"]!)x\(h) onscreen=\(w["kCGWindowIsOnscreen"] != nil) layer=\(w["kCGWindowLayer"]!)") }
}
