# UltraRealism Shaders

A professional Minecraft Java Edition shader pack for **Iris 1.7+** and **Sodium**, targeting Minecraft **1.21.1+**.

Inspired by Complementary Reimagined, BSL Shaders, and SEUS PTGI — combining their best visual qualities with extensive customization and stable performance.

---

## Features

### Rendering
- **Physically Based Rendering (PBR)** — full Cook-Torrance GGX BRDF with LabPBR resource pack support
- **Dynamic shadows** with PCF soft filtering and optional PCSS contact-hardening
- **Colored shadows** through stained glass
- **Screen-Space Reflections (SSR)** with roughness-based blur and sky fallback
- **Screen-Space Ambient Occlusion (SSAO)** — up to 64 samples
- **Bloom** — multi-iteration Kawase blur, emissive block support

### Sky & Atmosphere
- **Analytic atmospheric scattering** — Rayleigh + Mie single scatter
- **Procedural star field** with twinkling
- **Sun disk** with limb darkening and corona
- **Moon phases** (8 phases)
- **Aurora borealis** — animated curtain effect at night
- **Volumetric clouds** — 3D ray-marched or fast 2D mode

### Lighting
- **Volumetric god rays** — ray-marched through shadow frustum with blue-noise dithering
- **Atmospheric fog** — height-exponential density
- **Dynamic block light** with color temperature (Kelvin)
- **Subsurface scattering** approximation for leaves

### Water
- **Gerstner wave displacement** with 4 wave trains
- **Dynamic wave normals** with FBM detail ripples
- **SSR water reflections**
- **Underwater caustics**
- **Shoreline foam**
- **Rain puddles** with reflections
- **Wet surface sheen**

### Post-Processing
- **5 tone mapping operators**: Reinhard, Filmic, ACES, Uncharted 2, Lottes
- **Temporal Anti-Aliasing (TAA)** with Halton jitter + neighborhood clamping
- **Depth of Field** — hexagonal bokeh with auto-focus
- **Motion Blur** — velocity-based
- **CAS sharpening** (output + TAA recovery)
- **Anamorphic lens flares** with ghost reflections
- **Day/night color grading** with color temperature blending
- **Film grain**, **vignette**, **chromatic aberration**
- **Auto exposure / eye adaptation**

### Dimension Support
- **Nether** — red-orange ambient enhancement
- **End** — purple-tinted ambient
- **Underwater** — absorption, caustics, fog

### Animation
- **Waving leaves** — wind-displaced with FBM turbulence
- **Waving grass** — height-weighted vertex displacement
- **Storm wind** — wind strength scales with rain

---

## Installation

1. Install **Iris Shaders** from [irisshaders.dev](https://irisshaders.dev)
2. Install **Sodium** (bundled with Iris or from Modrinth)
3. Copy the `UltraRealism-Shaders` folder into `.minecraft/shaderpacks/`
4. Launch Minecraft, go to **Options → Video Settings → Shader Packs**
5. Select **UltraRealism-Shaders**

### Recommended Resource Packs (for PBR)
- **Patrix 32x** (LabPBR format)
- **SEUS PTGI HRR Texture Pack**
- **Continuum RT Texture Pack**

---

## Performance Presets

| Preset | Target GPU | Notes |
|--------|-----------|-------|
| **Low** | GTX 960 / RX 570 | PCF shadows off, no SSR, 2D clouds |
| **Medium** | GTX 1060 / RX 580 | PCF shadows, SSR low, volumetric clouds low |
| **High** | RTX 2070 / RX 6700 | All features on, high quality |
| **Ultra** | RTX 3080 / RX 6900 | Max quality settings |
| **Extreme** | RTX 4090 | PCSS, 64-sample SSAO, ultra SSR |

### Quick Performance Tips
- Reduce **Shadow Distance** (biggest performance impact)
- Disable **God Rays** or set to half resolution
- Switch **Cloud Type** to 2D Fast
- Disable **PCSS** shadows
- Reduce **SSR Quality**
- Enable **Half-Res Volumetrics** and **Half-Res SSR**

---

## Customization (100+ Settings)

Access via **Options → Video Settings → Shader Packs → Shader Options**

### Settings Pages
- **Shadow Settings** — distance, quality, softness, PCSS
- **Lighting & AO** — sun/ambient/block intensities, PBR, SSAO
- **Reflections** — SSR quality, strength, roughness blur
- **Water & Rain** — waves, foam, caustics, puddles
- **Sky & Atmosphere** — scattering, stars, sun disk
- **Clouds** — type, height, density, coverage, speed
- **Volumetrics & Fog** — god rays, fog density/type
- **Bloom & Glow** — strength, radius, emissive multiplier
- **Motion Blur & DOF** — strength, focal distance, auto-focus
- **Temporal AA** — blend, sharpening, jitter
- **Color Grading** — saturation, contrast, brightness, color temp
- **Lens Effects** — flares, vignette, film grain, chromatic aberration
- **Wind & Animation** — speed, strength, storm scaling
- **Special Effects** — aurora, nether/end/underwater enhancements
- **Performance** — half-res passes, distance fade, quality scale

---

## GBuffer Layout

| Buffer | Format | Contents |
|--------|--------|----------|
| colortex0 | RGBA8 | Albedo RGB, Baked AO |
| colortex1 | RGBA16F | Oct-encoded Normal, Roughness, F0 |
| colortex2 | RGBA8 | Metallic, Emissive, Material ID, SSS |
| colortex3 | RGBA8 | Lightmap UV |
| colortex4 | RGBA16F | TAA history |
| colortex5 | RG16F | Velocity vectors |
| colortex6 | RGBA16F | Lit scene accumulation |
| colortex7 | RGBA16F | Bloom accumulation |

## Composite Pass Order

| Pass | Purpose |
|------|---------|
| composite | Deferred PBR lighting, shadows, SSAO |
| composite1 | Screen-Space Reflections |
| composite2 | Volumetric lighting, fog, underwater |
| composite3 | Bloom luminance extraction |
| composite4 | Bloom blur + scene composite |
| composite5 | Temporal Anti-Aliasing |
| composite6 | Depth of Field |
| composite7 | Exposure, color grade, tone mapping |
| final | Sharpen, vignette, grain, lens flare, output |

---

## Requirements

- **Minecraft** 1.21.1 or newer
- **Iris Shaders** 1.7.0+
- **Sodium** 0.5.8+
- **Java** 21+
- **GPU** with OpenGL 3.3 / GLSL 3.30 support (any GPU from 2012+)
- **VRAM** 2 GB minimum, 4 GB recommended (for Ultra)

---

## License

MIT License — free to use, modify, and distribute with attribution.

---

*UltraRealism Shaders v1.0 — Built with modern GLSL for Iris Shaders*
