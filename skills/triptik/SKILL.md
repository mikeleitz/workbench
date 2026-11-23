---
name: triptik
description: "Create vintage AAA Triptik-style printable folded maps with route on one side and stop details on the reverse. Use when user wants a pocketable walking tour map, trip strip map, or AAA-style guide for a neighborhood, city walk, or short route."
type: workflow
lifecycle: active
---

# Triptik: Vintage AAA-Style Pocket Maps

Generate a two-sided printable PDF that looks and feels like a classic AAA Triptik: map on the front, location details and "what's interesting" on the back. Designed to print, fold, and carry in a pocket.

## When to Use
- User asks for a "Triptik", "AAA map", "pocket map", "foldable walking tour", or "printable route guide"
- They want a short walking or driving route with both visual map and descriptive reverse side
- Ideal for neighborhood tours, day trips, or self-guided sightseeing

## Core Workflow

1. **Gather route details**
   - Start point and end point (or loop)
   - Key stops (3 to 6 is ideal)
   - For each stop: name, address (if known), and 1 to 2 sentences of what makes it interesting
   - Approximate total distance/time if available

2. **Generate the map image (front)**
   - Use image generation with a precise prompt for vintage AAA Triptik aesthetic:
     - Aged beige paper texture, subtle folds
     - Black ink street grid
     - Bold red route line with arrows and numbered stops
     - Classic serif title banner
     - Compass rose, scale bar
     - Labels for major streets and landmarks
   - Orientation: landscape
   - Keep it clean and readable at print size

3. **Generate a clean reverse-side background**
   - Aged beige paper with folds and grain
   - Decorative black double-line border with ornate corner flourishes only
   - Empty clean content area. No logos, no ornamental frames, no decorative lines in the middle
   - This prevents text from colliding with graphics

4. **Create the two-sided PDF**
   - Use reportlab Canvas for precise control
   - **Page 1 (front):** Embed the map image with small margins (about 0.15 to 0.25 inch)
   - **Page 2 (back):** Draw the clean background full-page, then overlay text with these rules:
     - Title placed lower (~0.85" from top) so it clears corner flourishes
     - Left/right margins ≥ 0.9" so body text stays well inside the border
     - Headings: Times-Bold ~13 pt, dark red
     - Addresses: Times-Italic ~10.5 pt
     - Body: Times-Roman ~11 pt
     - Practical notes at the bottom
     - Footer raised (~0.55") to clear bottom border
   - Save the PDF in the working directory and show the path

5. **Deliver**
   - Give the PDF path
   - Give brief print instructions: double-sided, flip on long edge, fold once or twice

## Map Prompt Template
```
Vintage AAA Triptik-style strip map of [ROUTE DESCRIPTION]. Classic 1960s-1970s road atlas aesthetic on aged beige paper with subtle folds and texture. Black ink streets forming a grid of [KEY STREETS]. Bold red route line with arrows and numbered stops: 1. [STOP1], 2. [STOP2], ... Small labels for [LANDMARKS], compass rose, scale bar noting [DISTANCE], title banner "[TITLE]" in classic serif type, decorative border, clean and readable cartography.
```

## Reverse Background Prompt Template
```
Vintage AAA Triptik reverse side background. Aged beige paper with subtle folds, creases, and paper grain matching a 1960s-1970s road atlas. Decorative black double-line border with ornate corner flourishes only. Empty clean content area in the center and top for text. No logos, no ornamental frames, no decorative lines in the middle. Warm sepia tones, slight yellowing. Clean and printable, no text. Landscape orientation.
```

## Layout Rules (learned from practice)
- Always use a clean reverse background (borders + corners only)
- Title must sit clear of top flourishes
- Body margins ≥ 0.9" left/right to avoid running into the frame
- Prefer ~11 pt body text for readability when printed and folded
- Keep 4 to 6 stops. Longer descriptions need tighter leading or smaller type
- Always preview the reverse page before delivering

## Tips
- Prefer 4 to 6 stops for a clean layout
- Keep descriptions concise. They must fit on one page after folding
- Verify both generated images look correct before embedding
- Always render the final PDF so the user can download and print

## Common Issues
| Issue                                 | Fix                                                                             |
|---------------------------------------|---------------------------------------------------------------------------------|
| Text collides with border flourishes  | Increase margins to ≥ 0.9"; lower the title                                     |
| Decorative elements overlap body text | Regenerate reverse background with "corner flourishes only, empty content area" |
| Title looks misaligned or cut off     | Place title about 0.85 inch from top. Keep the font at 16 to 18 pt or smaller   |
| Empty space at bottom                 | Increase body font size or line spacing; add practical notes                    |
| Map text too small or cluttered       | Simplify labels in the generation prompt; regenerate                            |
| Image aspect ratio wrong              | Calculate height from source dimensions when placing Image                      |
