// =============================================================
//  UltraRealism Shaders — include/sky.glsl
//  Sun disk, moon, stars, clouds, aurora, sky composition
// =============================================================
#ifndef SKY_GLSL
#define SKY_GLSL

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/noise.glsl"
#include "/include/atmosphere.glsl"
#include "/include/uniforms.glsl"

// ---- Sun disk -----------------------------------------------
vec3 sunDisk(vec3 viewDir, vec3 sunDir) {
#if SUN_DISK == 0
    return vec3(0.0);
#endif
    float cosAngle = dot(viewDir, sunDir);
    float angle    = acos(clamp(cosAngle, -1.0, 1.0));
    float radius   = radians(0.265);  // physical sun radius

    if (angle < radius) {
        float edge = smoothstep(radius, radius * 0.8, angle);
        return vec3(1.2, 1.0, 0.8) * edge * SUN_INTENSITY * 0.05 * SUNLIGHT_STRENGTH;
    }

    // Corona / limb darkening
    float corona = pow(max(cosAngle - cos(radius * 3.0), 0.0) / (1.0 - cos(radius * 3.0)), 3.0);
    return vec3(0.6, 0.4, 0.2) * corona * 0.3;
}

// ---- Moon disk (phases) -------------------------------------
vec3 moonDisk(vec3 viewDir, vec3 moonDir, int phase) {
#if MOON_PHASE == 0
    return vec3(0.0);
#endif
    float cosAngle = dot(viewDir, moonDir);
    float angle    = acos(clamp(cosAngle, -1.0, 1.0));
    float radius   = radians(0.25);

    if (angle > radius) return vec3(0.0);

    float edge = smoothstep(radius, radius * 0.85, angle);

    // Compute moon phase mask
    // phase 0=full, 4=new, etc.  Map to lit fraction
    float phaseFrac = float(phase) / 8.0;
    vec3  moonTex   = vec3(0.9, 0.92, 0.95) * edge;

    // Terminator (crescent shadow)
    vec3  moonRight  = normalize(cross(moonDir, vec3(0.0, 1.0, 0.0)));
    float terminator = dot(normalize(viewDir - moonDir * cosAngle), moonRight);
    float shadowMask = clamp(terminator * (1.0 / (phaseFrac + 0.01) - 1.0), 0.0, 1.0);

    return moonTex * (1.0 - shadowMask) * 0.5;
}

// ---- Procedural star field ----------------------------------
vec3 stars(vec3 viewDir, float night) {
#if STARS_ENABLED == 0
    return vec3(0.0);
#endif
    if (night < 0.01) return vec3(0.0);

    // Create stable star positions via 3D hash
    vec3 p     = normalize(viewDir) * 400.0;
    vec3 cell  = floor(p);
    vec3 local = fract(p);

    float brightness = 0.0;
    for (int x = -1; x <= 1; x++) {
    for (int y = -1; y <= 1; y++) {
    for (int z = -1; z <= 1; z++) {
        vec3  neighbor = cell + vec3(x, y, z);
        vec3  point    = neighbor + hash33(neighbor) * 0.8;
        float dist     = length(p - point);
        float size     = hash13(neighbor) * 0.3 + 0.05;
        // Twinkle
        float twinkle  = sin(frameTimeCounter * (hash13(neighbor) * 3.0 + 1.0)
                         + hash13(neighbor * 13.7) * 6.28) * 0.3 + 0.7;
        brightness += smoothstep(size, 0.0, dist) * twinkle;
    }}}

    brightness = clamp(brightness, 0.0, 1.0);

    // Color variation
    vec3 starColor = mix(vec3(0.7, 0.8, 1.0), vec3(1.0, 0.95, 0.8),
                         hash13(cell * 1.27));

    return starColor * brightness * STARS_BRIGHTNESS * night;
}

// ---- Aurora borealis ----------------------------------------
vec3 auroraEffect(vec3 viewDir, float night, float time) {
#if AURORA == 0
    return vec3(0.0);
#endif
    if (night < 0.3 || viewDir.y < 0.05) return vec3(0.0);

    // Only show when looking up at high latitudes (approximate via seed)
    vec2  auv   = viewDir.xz / (viewDir.y + 0.01);
    float warp  = fbm2D(auv * 0.15 + vec2(time * 0.02, 0.0), 3, 2.0, 0.5);
    auv        += (warp - 0.5) * 2.0;

    float curtain = fbm2D(auv * 0.3 + vec2(time * 0.05, 0.0), 4, 2.1, 0.5);
    curtain = smoothstep(0.4, 0.7, curtain);

    float height = smoothstep(0.05, 0.4, viewDir.y);
    curtain     *= height;

    // Aurora color: green at bottom, purple/blue at top
    float hue = fbm2D(auv * 0.2 + vec2(time * 0.03), 2, 2.0, 0.5);
    vec3 auroraColor = mix(vec3(0.1, 1.0, 0.3),  // green
                           vec3(0.4, 0.1, 0.9),  // purple
                           hue);

    return auroraColor * curtain * AURORA_STRENGTH * night;
}

// ---- 2D cloud layer (fast) ----------------------------------
float cloudLayer2D(vec2 uv, float time) {
    uv += vec2(time * CLOUD_SPEED * 0.01, 0.0);
    float c = fbm2D(uv * 0.5,  3, 2.2, 0.55);
    c      += fbm2D(uv * 1.5 + vec2(1.7, 9.2), 2, 2.0, 0.5) * 0.4;
    return clamp(c - (1.0 - CLOUD_COVERAGE), 0.0, 1.0)
           / CLOUD_COVERAGE * CLOUD_DENSITY;
}

// ---- Volumetric cloud (ray-marched) -------------------------
#if CLOUD_TYPE == 1
float cloudDensity3D(vec3 p, float time) {
    p.xz += vec2(time * CLOUD_SPEED * 5.0, 0.0);
    float density = fbmWarp3D(p * 0.003, 4);
    density = max(0.0, density - (1.0 - CLOUD_COVERAGE));
    return density * CLOUD_DENSITY;
}

vec4 volumetricClouds(vec3 ro, vec3 rd, vec3 sunDir, float time) {
    float cloudBase = CLOUD_HEIGHT;
    float cloudTop  = cloudBase + 200.0;
    float tMin, tMax;
    // Intersect cloud slab
    if (abs(rd.y) < 0.001) return vec4(0.0);
    tMin = (cloudBase - ro.y) / rd.y;
    tMax = (cloudTop  - ro.y) / rd.y;
    if (tMin > tMax) { float tmp = tMin; tMin = tMax; tMax = tmp; }
    if (tMax < 0.0 || tMin > 20000.0) return vec4(0.0);
    tMin = max(tMin, 0.0);

    int   steps      = max(CLOUD_QUALITY * 8 + 8, 8);
    float stepSize   = (tMax - tMin) / float(steps);
    float transmit   = 1.0;
    vec3  scattered  = vec3(0.0);
    float phaseVal   = miePhase(dot(rd, sunDir), 0.5);

    for (int i = 0; i < steps; i++) {
        float t = tMin + (float(i) + 0.5) * stepSize;
        vec3  p = ro + rd * t;
        float d = cloudDensity3D(p, time);
        if (d < 0.001) continue;

        float sigmaE = d * 0.15;
        // Light march to sun
        float lightTransmit = 1.0;
        for (int j = 0; j < 4; j++) {
            vec3 lp = p + sunDir * float(j) * 50.0;
            lightTransmit *= exp(-cloudDensity3D(lp, time) * 0.15 * 50.0);
        }

        vec3 sunLight  = vec3(1.1, 1.0, 0.85) * lightTransmit * phaseVal;
        vec3 ambLight  = vec3(0.3, 0.5, 0.7) * 0.4;

        scattered += transmit * (sunLight + ambLight) * sigmaE * stepSize;
        transmit  *= exp(-sigmaE * stepSize);
        if (transmit < 0.01) break;
    }

    return vec4(scattered, 1.0 - transmit);
}
#endif

// ---- Main sky color composition -----------------------------
vec3 getSkyColor(vec3 viewDir, vec3 sunDir, vec3 moonDir,
                 float dayNight,          // 0=day, 1=night
                 float time,
                 int   moonPhaseVal) {

    vec3 sky = vec3(0.0);

#if ATMOSPHERIC_SCATTERING == 1
    sky = atmosphereScattering(viewDir, sunDir, 64.0, 6);
#else
    sky = skyColorFast(viewDir, sunDir) * (1.0 - dayNight)
        + nightSkyColor(viewDir, moonDir) * dayNight;
#endif

    // Blend in night sky at sunset/rise
    sky = mix(sky, nightSkyColor(viewDir, moonDir) * 0.5, dayNight);

    // Stars
    sky += stars(viewDir, dayNight);

    // Aurora
    sky += auroraEffect(viewDir, dayNight, time);

    // Sun
    if (dayNight < 0.9)
        sky += sunDisk(viewDir, sunDir) * (1.0 - dayNight);

    // Moon
    sky += moonDisk(viewDir, moonDir, moonPhaseVal);

    return max(sky, vec3(0.0));
}

#endif // SKY_GLSL
