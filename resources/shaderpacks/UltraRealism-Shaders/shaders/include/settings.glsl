// =============================================================
//  UltraRealism Shaders — include/settings.glsl
//  All default #define values — Iris overrides these from GUI
// =============================================================
#ifndef SETTINGS_GLSL
#define SETTINGS_GLSL

// ---- Quality Preset (0=Low 1=Med 2=High 3=Ultra 4=Extreme) -
#ifndef QUALITY_PRESET
  #define QUALITY_PRESET 1
#endif

// ---- Tone mapping (0=Reinhard 1=Filmic 2=ACES 3=Uncharted 4=Lottes)
#ifndef TONE_MAPPING
  #define TONE_MAPPING 2
#endif

// ---- Exposure -----------------------------------------------
#ifndef AUTO_EXPOSURE
  #define AUTO_EXPOSURE 1
#endif
#ifndef EXPOSURE
  #define EXPOSURE 1.0
#endif
#ifndef AUTO_EXPOSURE_SPEED
  #define AUTO_EXPOSURE_SPEED 1.0
#endif

// ---- Shadows ------------------------------------------------
#ifndef SHADOW_QUALITY
  #define SHADOW_QUALITY 2
#endif
#ifndef SHADOW_DISTANCE
  #define SHADOW_DISTANCE 128.0
#endif
#ifndef SHADOW_SOFTNESS
  #define SHADOW_SOFTNESS 2.0
#endif
#ifndef SHADOW_PCF
  #define SHADOW_PCF 1
#endif
#ifndef SHADOW_PCSS
  #define SHADOW_PCSS 0
#endif
#ifndef COLORED_SHADOWS
  #define COLORED_SHADOWS 1
#endif
#ifndef SHADOW_BIAS
  #define SHADOW_BIAS 0.0005
#endif

// ---- Lighting -----------------------------------------------
#ifndef SUNLIGHT_STRENGTH
  #define SUNLIGHT_STRENGTH 1.0
#endif
#ifndef AMBIENT_STRENGTH
  #define AMBIENT_STRENGTH 0.5
#endif
#ifndef BLOCKLIGHT_STRENGTH
  #define BLOCKLIGHT_STRENGTH 1.0
#endif
#ifndef BLOCKLIGHT_TEMP
  #define BLOCKLIGHT_TEMP 3200.0
#endif
#ifndef PBR_ENABLED
  #define PBR_ENABLED 1
#endif
#ifndef SSAO_ENABLED
  #define SSAO_ENABLED 1
#endif
#ifndef SSAO_QUALITY
  #define SSAO_QUALITY 2
#endif
#ifndef SSAO_STRENGTH
  #define SSAO_STRENGTH 1.0
#endif
#ifndef SSAO_RADIUS
  #define SSAO_RADIUS 0.5
#endif

// ---- Reflections --------------------------------------------
#ifndef SSR_ENABLED
  #define SSR_ENABLED 1
#endif
#ifndef SSR_QUALITY
  #define SSR_QUALITY 2
#endif
#ifndef SSR_STRENGTH
  #define SSR_STRENGTH 1.0
#endif
#ifndef SSR_ROUGHNESS
  #define SSR_ROUGHNESS 1
#endif
#ifndef ENV_REFLECTIONS
  #define ENV_REFLECTIONS 1
#endif

// ---- Water --------------------------------------------------
#ifndef WATER_QUALITY
  #define WATER_QUALITY 2
#endif
#ifndef WAVE_STRENGTH
  #define WAVE_STRENGTH 1.0
#endif
#ifndef WAVE_SPEED
  #define WAVE_SPEED 1.0
#endif
#ifndef WATER_FOAM
  #define WATER_FOAM 1
#endif
#ifndef CAUSTICS
  #define CAUSTICS 1
#endif
#ifndef WATER_CLARITY
  #define WATER_CLARITY 0.8
#endif
#ifndef RAIN_PUDDLES
  #define RAIN_PUDDLES 1
#endif
#ifndef WET_SURFACES
  #define WET_SURFACES 1
#endif

// ---- Sky ----------------------------------------------------
#ifndef SKY_QUALITY
  #define SKY_QUALITY 2
#endif
#ifndef ATMOSPHERIC_SCATTERING
  #define ATMOSPHERIC_SCATTERING 1
#endif
#ifndef RAYLEIGH_STRENGTH
  #define RAYLEIGH_STRENGTH 1.0
#endif
#ifndef MIE_STRENGTH
  #define MIE_STRENGTH 1.0
#endif
#ifndef SUN_DISK
  #define SUN_DISK 1
#endif
#ifndef MOON_PHASE
  #define MOON_PHASE 1
#endif
#ifndef STARS_ENABLED
  #define STARS_ENABLED 1
#endif
#ifndef STARS_BRIGHTNESS
  #define STARS_BRIGHTNESS 1.0
#endif

// ---- Clouds -------------------------------------------------
#ifndef CLOUDS_ENABLED
  #define CLOUDS_ENABLED 1
#endif
#ifndef CLOUD_TYPE
  #define CLOUD_TYPE 1
#endif
#ifndef CLOUD_QUALITY
  #define CLOUD_QUALITY 2
#endif
#ifndef CLOUD_HEIGHT
  #define CLOUD_HEIGHT 192.0
#endif
#ifndef CLOUD_DENSITY
  #define CLOUD_DENSITY 0.6
#endif
#ifndef CLOUD_SPEED
  #define CLOUD_SPEED 0.3
#endif
#ifndef CLOUD_COVERAGE
  #define CLOUD_COVERAGE 0.5
#endif
#ifndef CLOUD_SHADOWS
  #define CLOUD_SHADOWS 0
#endif

// ---- Volumetric Lighting ------------------------------------
#ifndef VOLUMETRIC_LIGHT
  #define VOLUMETRIC_LIGHT 1
#endif
#ifndef VOLUMETRIC_QUALITY
  #define VOLUMETRIC_QUALITY 2
#endif
#ifndef VOLUMETRIC_STRENGTH
  #define VOLUMETRIC_STRENGTH 1.0
#endif
#ifndef FOG_TYPE
  #define FOG_TYPE 1
#endif
#ifndef FOG_DENSITY
  #define FOG_DENSITY 0.5
#endif
#ifndef FOG_START
  #define FOG_START 0.0
#endif

// ---- Bloom --------------------------------------------------
#ifndef BLOOM_ENABLED
  #define BLOOM_ENABLED 1
#endif
#ifndef BLOOM_QUALITY
  #define BLOOM_QUALITY 2
#endif
#ifndef BLOOM_STRENGTH
  #define BLOOM_STRENGTH 0.3
#endif
#ifndef BLOOM_RADIUS
  #define BLOOM_RADIUS 1.0
#endif
#ifndef EMISSIVE_BLOOM
  #define EMISSIVE_BLOOM 1
#endif
#ifndef EMISSIVE_BLOOM_STRENGTH
  #define EMISSIVE_BLOOM_STRENGTH 1.5
#endif

// ---- DOF ----------------------------------------------------
#ifndef DOF_ENABLED
  #define DOF_ENABLED 0
#endif
#ifndef DOF_QUALITY
  #define DOF_QUALITY 2
#endif
#ifndef DOF_STRENGTH
  #define DOF_STRENGTH 1.0
#endif
#ifndef DOF_FOCAL_DISTANCE
  #define DOF_FOCAL_DISTANCE 10.0
#endif
#ifndef DOF_AUTOFOCUS
  #define DOF_AUTOFOCUS 1
#endif

// ---- Motion Blur --------------------------------------------
#ifndef MOTION_BLUR
  #define MOTION_BLUR 0
#endif
#ifndef MOTION_BLUR_STRENGTH
  #define MOTION_BLUR_STRENGTH 0.5
#endif

// ---- TAA ----------------------------------------------------
#ifndef TAA_ENABLED
  #define TAA_ENABLED 1
#endif
#ifndef TAA_STRENGTH
  #define TAA_STRENGTH 0.9
#endif
#ifndef TAA_SHARPENING
  #define TAA_SHARPENING 1
#endif
#ifndef TAA_JITTER
  #define TAA_JITTER 1.0
#endif

// ---- Color Grading ------------------------------------------
#ifndef SATURATION
  #define SATURATION 1.0
#endif
#ifndef CONTRAST
  #define CONTRAST 1.0
#endif
#ifndef BRIGHTNESS
  #define BRIGHTNESS 0.0
#endif
#ifndef VIBRANCE
  #define VIBRANCE 0.0
#endif
#ifndef DAY_TEMPERATURE
  #define DAY_TEMPERATURE 6500.0
#endif
#ifndef NIGHT_TEMPERATURE
  #define NIGHT_TEMPERATURE 4200.0
#endif
#ifndef SUNSET_STRENGTH
  #define SUNSET_STRENGTH 1.0
#endif

// ---- Lens Effects -------------------------------------------
#ifndef SHARPENING
  #define SHARPENING 1
#endif
#ifndef SHARPENING_STRENGTH
  #define SHARPENING_STRENGTH 0.3
#endif
#ifndef LENS_FLARE
  #define LENS_FLARE 1
#endif
#ifndef LENS_FLARE_STRENGTH
  #define LENS_FLARE_STRENGTH 0.5
#endif
#ifndef VIGNETTE
  #define VIGNETTE 1
#endif
#ifndef VIGNETTE_STRENGTH
  #define VIGNETTE_STRENGTH 0.3
#endif
#ifndef FILM_GRAIN
  #define FILM_GRAIN 0
#endif
#ifndef FILM_GRAIN_STRENGTH
  #define FILM_GRAIN_STRENGTH 0.02
#endif
#ifndef CHROMATIC_ABERRATION
  #define CHROMATIC_ABERRATION 0
#endif
#ifndef CHROMATIC_STRENGTH
  #define CHROMATIC_STRENGTH 0.003
#endif

// ---- Animation ----------------------------------------------
#ifndef WAVING_LEAVES
  #define WAVING_LEAVES 1
#endif
#ifndef WAVING_GRASS
  #define WAVING_GRASS 1
#endif
#ifndef WAVING_WATER
  #define WAVING_WATER 1
#endif
#ifndef WIND_STRENGTH
  #define WIND_STRENGTH 1.0
#endif
#ifndef WIND_SPEED
  #define WIND_SPEED 1.0
#endif
#ifndef WIND_AFFECTED_BY_RAIN
  #define WIND_AFFECTED_BY_RAIN 1
#endif

// ---- Special Effects ----------------------------------------
#ifndef AURORA
  #define AURORA 1
#endif
#ifndef AURORA_STRENGTH
  #define AURORA_STRENGTH 1.0
#endif
#ifndef NETHER_EFFECTS
  #define NETHER_EFFECTS 1
#endif
#ifndef END_EFFECTS
  #define END_EFFECTS 1
#endif
#ifndef UNDERWATER_EFFECTS
  #define UNDERWATER_EFFECTS 1
#endif

// ---- Performance --------------------------------------------
#ifndef HALF_RES_VOLUMETRICS
  #define HALF_RES_VOLUMETRICS 0
#endif
#ifndef HALF_RES_SSR
  #define HALF_RES_SSR 0
#endif
#ifndef RENDER_DISTANCE_FADE
  #define RENDER_DISTANCE_FADE 1
#endif
#ifndef EFFECT_QUALITY_SCALE
  #define EFFECT_QUALITY_SCALE 1.0
#endif

// ---- Derived SSAO sample counts from quality level ----------
#if SSAO_QUALITY == 0
  #define SSAO_SAMPLES 8
#elif SSAO_QUALITY == 1
  #define SSAO_SAMPLES 16
#elif SSAO_QUALITY == 2
  #define SSAO_SAMPLES 32
#else
  #define SSAO_SAMPLES 64
#endif

// ---- Derived volumetric step counts -------------------------
#if VOLUMETRIC_QUALITY == 0
  #define VOL_STEPS 8
#elif VOLUMETRIC_QUALITY == 1
  #define VOL_STEPS 16
#elif VOLUMETRIC_QUALITY == 2
  #define VOL_STEPS 32
#else
  #define VOL_STEPS 64
#endif

// ---- Derived SSR step counts --------------------------------
#if SSR_QUALITY == 0
  #define SSR_STEPS 32
#elif SSR_QUALITY == 1
  #define SSR_STEPS 64
#elif SSR_QUALITY == 2
  #define SSR_STEPS 128
#else
  #define SSR_STEPS 256
#endif

// ---- Material IDs (packed into colortex2.g) -----------------
#define MAT_DEFAULT    0.0
#define MAT_WATER      0.5
#define MAT_EMISSIVE   1.0

// ---- Constants ----------------------------------------------
#define PI   3.14159265358979323846
#define TAU  6.28318530717958647692
#define PHI  1.61803398874989484820

#endif // SETTINGS_GLSL
