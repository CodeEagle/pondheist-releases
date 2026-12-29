## Visual Verification Gate (`visual-verify` v1.0) — **FAIL**

- **Project**: `PondHeist`
- **Cases Passed**: **38 / 40**
- **Checks Passed**: **298 / 300**

| Case ID | Mode / Preset | Status | Checks | Key Metrics | Failed Checks |
| :--- | :--- | :---: | :---: | :--- | :--- |
| `screen_01` | `overlay / ui-design-overlay` | **FAIL** | 18/19 | SSIM=0.987, MAE=1.05, ghost=2.85% | ghost_ratio=0.0285 (need <= 0.025) |
| `screen_02` | `overlay / ui-design-overlay` | PASS | 10/10 | SSIM=0.986, MAE=0.63, ghost=0.69% | — |
| `screen_03` | `overlay / ui-design-overlay` | PASS | 11/11 | SSIM=0.982, MAE=0.85, ghost=0.84% | — |
| `screen_04` | `overlay / ui-design-overlay` | PASS | 8/8 | SSIM=1.000, MAE=0.01, ghost=0.00% | — |
| `screen_05` | `overlay / ui-design-overlay` | PASS | 10/10 | SSIM=0.960, MAE=1.73, ghost=2.06% | — |
| `screen_06` | `overlay / ui-design-overlay` | PASS | 9/9 | SSIM=0.973, MAE=1.19, ghost=1.59% | — |
| `screen_07` | `overlay / ui-design-overlay` | **FAIL** | 11/12 | SSIM=0.961, MAE=2.75, ghost=6.14% | ghost_ratio=0.0614 (need <= 0.025) |
| `screen_01_metal_cpu_parity` | `triptych / metal-cpu-parity` | PASS | 3/3 | SSIM=0.945, MAE=5.78 | — |
| `screen_01_optical_audit` | `audit / screen-optical-audit` | PASS | 6/6 | std=51.4, sobel=12.74, hotspot=0.002, border=1.000 | — |
| `screen_05_optical_audit` | `audit / screen-optical-audit` | PASS | 6/6 | std=35.9, sobel=5.15, hotspot=0.000, border=1.000 | — |
| `screen_07_optical_audit` | `audit / screen-optical-audit` | PASS | 6/6 | std=68.8, sobel=10.50, hotspot=0.005, border=1.000 | — |
| `ui_cinnabar_seal_stamp` | `audit / 3d-asset-qa` | PASS | 6/6 | std=33.9, sobel=16.13, hotspot=0.000, border=0.000 | — |
| `ui_scroll_silk_body` | `audit / backdrop-asset-qa` | PASS | 5/5 | std=28.3, sobel=8.01, hotspot=0.000, border=1.000 | — |
| `ui_courtyard_defense_stage` | `audit / backdrop-asset-qa` | PASS | 7/7 | std=43.3, sobel=4.80, hotspot=0.000, border=0.042 | — |
| `ui_jiangnan_night_canal_map` | `audit / backdrop-asset-qa` | PASS | 5/5 | std=24.4, sobel=3.78, hotspot=0.000, border=1.000 | — |
| `ui_celadon_bait_dish` | `audit / 3d-asset-qa` | PASS | 6/6 | std=55.0, sobel=11.79, hotspot=0.004, border=0.000 | — |
| `ui_carved_jade_crescent` | `audit / 3d-asset-qa` | PASS | 6/6 | std=60.1, sobel=10.05, hotspot=0.011, border=0.000 | — |
| `ui_bamboo_brass_reel` | `audit / 3d-asset-qa` | PASS | 6/6 | std=47.6, sobel=10.89, hotspot=0.000, border=0.000 | — |
| `ui_talisman_slap` | `audit / 3d-asset-qa` | PASS | 10/10 | std=30.7, sobel=7.91, hotspot=0.000, border=0.033 | — |
| `ui_talisman_otter` | `audit / 3d-asset-qa` | PASS | 10/10 | std=36.1, sobel=7.61, hotspot=0.000, border=0.031 | — |
| `ui_talisman_bait` | `audit / 3d-asset-qa` | PASS | 10/10 | std=32.5, sobel=7.42, hotspot=0.000, border=0.031 | — |
| `ui_v6_plaque_celadon_bracket` | `audit / 3d-asset-qa` | PASS | 7/7 | std=40.1, sobel=7.75, hotspot=0.025, border=0.000 | — |
| `ui_v6_coin_badge_bronze` | `audit / 3d-asset-qa` | PASS | 7/7 | std=62.3, sobel=13.99, hotspot=0.000, border=0.000 | — |
| `ui_v6_bait_pill_bronze` | `audit / 3d-asset-qa` | PASS | 7/7 | std=30.4, sobel=10.00, hotspot=0.000, border=0.000 | — |
| `ui_v6_dock_bar_celadon` | `audit / 3d-asset-qa` | PASS | 7/7 | std=34.9, sobel=4.97, hotspot=0.015, border=0.000 | — |
| `ui_v6_card_filigree_active` | `audit / 3d-asset-qa` | PASS | 7/7 | std=26.0, sobel=3.13, hotspot=0.000, border=0.000 | — |
| `ui_v6_card_filigree_ivory` | `audit / 3d-asset-qa` | PASS | 7/7 | std=16.6, sobel=2.54, hotspot=0.000, border=0.000 | — |
| `ui_v6_pond_thumb_02_courtyard` | `audit / 3d-asset-qa` | PASS | 7/7 | std=42.2, sobel=11.99, hotspot=0.003, border=0.000 | — |
| `ui_v6_pond_thumb_03_stream` | `audit / 3d-asset-qa` | PASS | 7/7 | std=39.8, sobel=12.08, hotspot=0.003, border=0.000 | — |
| `ui_v6_eco_predator_snakehead` | `audit / 3d-asset-qa` | PASS | 7/7 | std=46.8, sobel=19.48, hotspot=0.000, border=0.000 | — |
| `ui_v6_eco_minnow_shoal` | `audit / 3d-asset-qa` | PASS | 7/7 | std=40.9, sobel=19.75, hotspot=0.011, border=0.000 | — |
| `ui_v6_eco_flora_spring` | `audit / 3d-asset-qa` | PASS | 7/7 | std=45.6, sobel=23.75, hotspot=0.008, border=0.000 | — |
| `ui_v6_raid_console_frame` | `audit / 3d-asset-qa` | PASS | 7/7 | std=23.3, sobel=4.36, hotspot=0.000, border=0.000 | — |
| `ui_v6_raid_title_plaque` | `audit / 3d-asset-qa` | PASS | 7/7 | std=33.6, sobel=9.31, hotspot=0.000, border=0.000 | — |
| `ui_v6_raid_btn_jade` | `audit / 3d-asset-qa` | PASS | 7/7 | std=35.4, sobel=8.37, hotspot=0.000, border=0.000 | — |
| `ui_v6_raid_btn_crimson` | `audit / 3d-asset-qa` | PASS | 7/7 | std=33.4, sobel=8.64, hotspot=0.000, border=0.000 | — |
| `screen_08_desktop_home_audit` | `audit / screen-optical-audit` | PASS | 6/6 | std=70.2, sobel=8.60, hotspot=0.005, border=1.000 | — |
| `screen_09_desktop_raid_audit` | `audit / screen-optical-audit` | PASS | 6/6 | std=30.9, sobel=2.75, hotspot=0.000, border=1.000 | — |
| `screen_10_desktop_compendium_audit` | `audit / screen-optical-audit` | PASS | 6/6 | std=70.1, sobel=8.68, hotspot=0.005, border=1.000 | — |
| `app_icon_macos_1024` | `audit / 3d-asset-qa` | PASS | 6/6 | std=58.6, sobel=5.40, hotspot=0.001, border=0.000 | — |

### Blocking Visual Regressions Detected

- `screen_01: ghost_ratio=0.0285 (need <= 0.025)`
- `screen_07: ghost_ratio=0.0614 (need <= 0.025)`
