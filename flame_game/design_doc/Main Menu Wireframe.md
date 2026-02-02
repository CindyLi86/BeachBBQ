# Main Menu Wireframe

This wireframe outlines the flow and layout for the BBQ Master main menu.

---

## 1. Main Menu Screen

+-------------------------------+
|           BBQ Master          |  ← Title (Upper Center)
|                               |
|   [ Start ]                   |
|   [ Rules ]                   |
|   [ Shop (coming soon) ]      |
|   [ Settings ]                |
|   [ About ]                   |  ← Vertical button list (Center)
|                               |
|           v1.0.0              |  ← Version (Footer)
+-------------------------------+

### Button Behaviors
- Start: dives into the start flow
- Rules: opens an overlay with game rules
- Shop: placeholder panel (“Feature coming soon”)
- Settings: opens audio sliders panel
- About: opens info panel about contributors & tools

---

## 2. Start Flow
1. Difficulty Selection Overlay
   - Panel centered, semi-transparent dark backdrop
   - Buttons: Easy / Medium / Hard
   - "Back" icon to return to Main Menu
2. Level Selection Screen
   - Grid view of levels: Level 1, 2, 3… (locked/unlocked states)
   - Scrollable if >6 levels
   - "Back" to Difficulty Selection
3. Countdown Overlay
   - Full-screen semi-transparent overlay
   - Large central number (3 → 2 → 1) with fade animation
   - Upon reaching 0, dismiss and start game

---

## 3. Rules Panel
- Full-screen overlay with scrollable text area
- Close (X) in top-right corner
- Backdrop dims underlying menu

---

## 4. Shop Placeholder
- Full-screen overlay
- Message: “Coming soon!”
- Close (X) to return

---

## 5. Settings Panel
- Full-screen overlay with three horizontal sliders:
  • Ambient Noise
  • Background Music
  • SFX
- Slider values persist between sessions
- Buttons: [Save] & [Back]

---

## 6. About Panel
- Full-screen overlay
- Sections:
  • Contributors (names / roles)
  • Development Tools (Unity, Photoshop, etc.)
- Close (X) to return

---

**Next Steps:**
- Review button styling (colors, fonts)
- Create art mock-up for each panel
- Define transition animations