// SPDX-License-Identifier: GPL-3.0-or-later
//
// crt-display: CRT screen and video signal effect for Magpie (MagpieFX)
// License: GNU GPL, version 2 or (at your option) any later version.
// Distributed without any warranty.
//
// Authors and sources:
//   Laurent de Soras (Firesledge / cretindesalpes) - original crt_display script
//   realfinder (AVS-Stuff) - source of the AVS+ high bit depth version
//   cgwg, Themaister, DOLLS (2010-2016) - phosphor persistence (GPL v2+)
//   David Hoskins (2014) - hash function (MIT)
//   guest(r), kokoko3k - ideas for raster bloom and black crush (no code)
//   Antonio Orefice (kokoko3k, 2024) - resolution switch glitch (GPL v3+);
//   because of it, this file as a whole is distributed under GPL v3+
//   claude assessment - this slang port and added features done by Jobima using claude
//
// MagpieFX version: done by Jobima using claude assessment

//!MAGPIE EFFECT
//!VERSION 4
//!SORT_NAME crt-display

//!USE _DYNAMIC

//!PARAMETER
//!LABEL Video connection stage
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 1
int SIG_STAGE;

//!PARAMETER
//!LABEL Game frame rate (50 = PAL)
//!DEFAULT 60
//!MIN 1
//!MAX 240
//!STEP 1
int OriginalFPS;

//!PARAMETER
//!LABEL 0 RAW,1 VGA,2 SCART,3 Component,4 S-Video,5 Composite,6 RF
//!DEFAULT 5
//!MIN 0
//!MAX 6
//!STEP 1
int SIG_TYPE;

//!PARAMETER
//!LABEL Color system (0 auto NTSC/PAL, 1 NTSC, 2 PAL, 3 SECAM)
//!DEFAULT 0
//!MIN 0
//!MAX 3
//!STEP 1
int TV_STANDARD;

//!PARAMETER
//!LABEL NTSC machine (0 = generic, 1 = Genesis, 2 = CGA/Apple II)
//!DEFAULT 0
//!MIN 0
//!MAX 2
//!STEP 1
int TV_SYSTEM;

//!PARAMETER
//!LABEL NTSC color phase (0 = auto by width, 2 or 3 lines)
//!DEFAULT 0
//!MIN 0
//!MAX 3
//!STEP 1
int TV_PHASE;

//!PARAMETER
//!LABEL Dot patterns in brightness (0 = none)
//!DEFAULT 0.4
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float TV_ARTIFACTS;

//!PARAMETER
//!LABEL Coloring strength (waterfalls, fine detail)
//!DEFAULT 0.25
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float TV_COLOR;

//!PARAMETER
//!LABEL Color bleeding (filter width, cycles)
//!DEFAULT 3
//!MIN 2
//!MAX 8
//!STEP 1
int TV_CHROMAW;

//!PARAMETER
//!LABEL Luma filter width (cycles, lower = sharper)
//!DEFAULT 2
//!MIN 1
//!MAX 4
//!STEP 1
int TV_LUMAW;

//!PARAMETER
//!LABEL Extra smoothing of fine detail (dithering)
//!DEFAULT 0.6
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float TV_HFSOFT;

//!PARAMETER
//!LABEL Luma sharpness
//!DEFAULT 0.2
//!MIN 0.0
//!MAX 2.0
//!STEP 0.05
float TV_SHARP;

//!PARAMETER
//!LABEL Color saturation
//!DEFAULT 1.0
//!MIN 0.0
//!MAX 2.0
//!STEP 0.05
float TV_SAT;

//!PARAMETER
//!LABEL Hue / phase error (degrees)
//!DEFAULT 0
//!MIN -45
//!MAX 45
//!STEP 1
int TV_HUE;

//!PARAMETER
//!LABEL Color carrier frequency multiplier
//!DEFAULT 1.0
//!MIN 0.5
//!MAX 2.0
//!STEP 0.01
float TV_CARRIER;

//!PARAMETER
//!LABEL Dot crawl movement (0 = still)
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 1
int TV_CRAWL;

//!PARAMETER
//!LABEL NTSC comb filter (less dot crawl and rainbows)
//!DEFAULT 1.0
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float TV_COMB;

//!PARAMETER
//!LABEL PAL delay line (averages two lines)
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 1
int TV_DELAYLINE;

//!PARAMETER
//!LABEL Show the mode on screen after a change
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 1
int OSD;

//!PARAMETER
//!LABEL On-screen text time (seconds)
//!DEFAULT 3.0
//!MIN 1.0
//!MAX 4.0
//!STEP 0.5
float OSD_TIME;

//!PARAMETER
//!LABEL SECAM fire (red/blue flares after sharp edges)
//!DEFAULT 0.2
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float SECAM_FIRE;

//!PARAMETER
//!LABEL SECAM fire length (source pixels)
//!DEFAULT 10
//!MIN 2
//!MAX 24
//!STEP 1
int SECAM_FIRELEN;

//!PARAMETER
//!LABEL RF noise (snow)
//!DEFAULT 0.025
//!MIN 0.0
//!MAX 0.2
//!STEP 0.005
float RF_NOISE;

//!PARAMETER
//!LABEL RF extra softness
//!DEFAULT 0.2
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float RF_SOFT;

//!PARAMETER
//!LABEL SCART cable softness
//!DEFAULT 0.4
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float SCART_SOFT;

//!PARAMETER
//!LABEL VGA cable softness
//!DEFAULT 0.25
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float VGA_SOFT;

//!PARAMETER
//!LABEL Component cable softness
//!DEFAULT 0.5
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float COMPONENT_SOFT;

//!PARAMETER
//!LABEL S-Video cable softness
//!DEFAULT 0.65
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float SVIDEO_SOFT;

//!PARAMETER
//!LABEL Distance between scanlines
//!DEFAULT 1.0
//!MIN 1.0
//!MAX 1.8
//!STEP 0.05
float SCANDIST;

//!PARAMETER
//!LABEL Vertical sharpness
//!DEFAULT 1.0
//!MIN 0.5
//!MAX 2.0
//!STEP 0.05
float SHARPV;

//!PARAMETER
//!LABEL Beam shape
//!DEFAULT 1.0
//!MIN 1.0
//!MAX 3.0
//!STEP 0.1
float BEAMSHAPE;

//!PARAMETER
//!LABEL Scanline vertical centering (-1 = auto)
//!DEFAULT -1.0
//!MIN -1.0
//!MAX 1.0
//!STEP 0.05
float VOFF;

//!PARAMETER
//!LABEL Horizontal beam focus
//!DEFAULT 1.0
//!MIN 0.5
//!MAX 2.0
//!STEP 0.05
float SHARPH;

//!PARAMETER
//!LABEL Electronic low-pass cutoff (1 = off)
//!DEFAULT 1.0
//!MIN 0.5
//!MAX 1.0
//!STEP 0.01
float CUTOFF;

//!PARAMETER
//!LABEL Final horizontal blur (-1 = auto)
//!DEFAULT -1.0
//!MIN -1.0
//!MAX 3.0
//!STEP 0.1
float BLURH;

//!PARAMETER
//!LABEL Vertical color shift
//!DEFAULT 0.0
//!MIN -0.25
//!MAX 0.25
//!STEP 0.01
float VCS;

//!PARAMETER
//!LABEL Smear to the right (0 = off)
//!DEFAULT 0.003
//!MIN 0.0
//!MAX 0.5
//!STEP 0.001
float GUN_SMEAR;

//!PARAMETER
//!LABEL Smear length (source pixels)
//!DEFAULT 4.0
//!MIN 0.5
//!MAX 24.0
//!STEP 0.5
float GUN_LENGTH;

//!PARAMETER
//!LABEL Gun overload starts at brightness
//!DEFAULT 0.5
//!MIN 0.0
//!MAX 0.95
//!STEP 0.05
float GUN_THRESH;

//!PARAMETER
//!LABEL Shape (0 = flat, 1 = spherical, 2 = cylindrical/Trinitron)
//!DEFAULT 0
//!MIN 0
//!MAX 2
//!STEP 1
int CURVE_TYPE;

//!PARAMETER
//!LABEL Curvature amount
//!DEFAULT 0.08
//!MIN 0.0
//!MAX 0.3
//!STEP 0.01
float CURVE_AMOUNT;

//!PARAMETER
//!LABEL Rounded corners
//!DEFAULT 0.03
//!MIN 0.0
//!MAX 0.15
//!STEP 0.005
float CURVE_CORNER;

//!PARAMETER
//!LABEL Curve the phosphor mask too (may add moire)
//!DEFAULT 0
//!MIN 0
//!MAX 1
//!STEP 1
int CURVE_MASK;

//!PARAMETER
//!LABEL Interlacing (-1 = auto for 480/576, 0 = off, 1 = on)
//!DEFAULT -1
//!MIN -1
//!MAX 1
//!STEP 1
int INTERLACE;

//!PARAMETER
//!LABEL Field order (swap if image jitters oddly)
//!DEFAULT 0
//!MIN 0
//!MAX 1
//!STEP 1
int FIELDORDER;

//!PARAMETER
//!LABEL Interlace flicker reduction
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float DEFLICKER;

//!PARAMETER
//!LABEL Phosphors (-1 = auto, 0 = off, 1 = on)
//!DEFAULT -1
//!MIN -1
//!MAX 1
//!STEP 1
int PHOSPHOR;

//!PARAMETER
//!LABEL Phosphor triads per source pixel (0 = auto)
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 4.0
//!STEP 0.05
float PPP;

//!PARAMETER
//!LABEL Phosphor grid (-1 = auto, 0 = off, 1 = on)
//!DEFAULT -1
//!MIN -1
//!MAX 1
//!STEP 1
int PGRID;

//!PARAMETER
//!LABEL Mask width px (0=auto, 1=original, 2=green/magenta, 3+=RGB)
//!DEFAULT 0
//!MIN 0
//!MAX 6
//!STEP 1
int MASK_PIXELS;

//!PARAMETER
//!LABEL Mask strength (whole pixel widths)
//!DEFAULT 0.6
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float MASK_DEPTH;

//!PARAMETER
//!LABEL Cromaclear mask amount
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float CROMACLEAR;

//!PARAMETER
//!LABEL Cromaclear units per scanline (0 = auto)
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 4.0
//!STEP 0.05
float MASKPP;

//!PARAMETER
//!LABEL Moire reduction (0 = off)
//!DEFAULT 1.0
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float ANTIMOIRE;

//!PARAMETER
//!LABEL Contrast (0 = auto)
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 12.0
//!STEP 0.1
float CONTRAST;

//!PARAMETER
//!LABEL Emulated CRT gamma
//!DEFAULT 2.4
//!MIN 1.8
//!MAX 3.0
//!STEP 0.05
float CRTGAMMA;

//!PARAMETER
//!LABEL Soft clipping
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float SOFTCLIP;

//!PARAMETER
//!LABEL Blue gain
//!DEFAULT 1.0
//!MIN 0.8
//!MAX 1.5
//!STEP 0.01
float GAINB;

//!PARAMETER
//!LABEL CRT effect mix
//!DEFAULT 1.0
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float MIXAMT;

//!PARAMETER
//!LABEL Raster bloom: size change %
//!DEFAULT 1.0
//!MIN 0.0
//!MAX 10.0
//!STEP 0.25
float FB_BLOOM;

//!PARAMETER
//!LABEL Bloom: 0 = only grows, 1 = only shrinks
//!DEFAULT 0.5
//!MIN 0.0
//!MAX 1.0
//!STEP 0.05
float FB_PIVOT;

//!PARAMETER
//!LABEL Bright lines get wider %
//!DEFAULT 0.5
//!MIN 0.0
//!MAX 8.0
//!STEP 0.25
float FB_LINE;

//!PARAMETER
//!LABEL Bright lines shift sideways %
//!DEFAULT 0.0
//!MIN -3.0
//!MAX 3.0
//!STEP 0.1
float FB_BEND;

//!PARAMETER
//!LABEL Voltage recovery time (% of frame)
//!DEFAULT 4.0
//!MIN 0.5
//!MAX 25.0
//!STEP 0.5
float FB_RECOVERY;

//!PARAMETER
//!LABEL Crushed blacks on bright pictures
//!DEFAULT 0.05
//!MIN 0.0
//!MAX 0.3
//!STEP 0.01
float FB_CRUSH;

//!PARAMETER
//!LABEL Response smoothing over frames
//!DEFAULT 0.8
//!MIN 0.0
//!MAX 0.98
//!STEP 0.02
float FB_SMOOTH;

//!PARAMETER
//!LABEL Phosphor persistence amplitude (0 = off)
//!DEFAULT 0.04
//!MIN 0.0
//!MAX 0.2
//!STEP 0.01
float PAMP;

//!PARAMETER
//!LABEL Phosphor decay power (higher = shorter)
//!DEFAULT 1.8
//!MIN 0.5
//!MAX 3.0
//!STEP 0.05
float PPOWER;

//!PARAMETER
//!LABEL Glow amount
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 2.0
//!STEP 0.05
float GLOWGAIN;

//!PARAMETER
//!LABEL Glow width (triads)
//!DEFAULT 4.0
//!MIN 0.0
//!MAX 12.0
//!STEP 0.5
float GLOWH;

//!PARAMETER
//!LABEL Glow height (scanlines)
//!DEFAULT 1.0
//!MIN 0.0
//!MAX 3.0
//!STEP 0.25
float GLOWV;

//!PARAMETER
//!LABEL Glow sensitivity
//!DEFAULT 2.0
//!MIN 1.0
//!MAX 6.0
//!STEP 0.25
float GLOWSENS;

//!PARAMETER
//!LABEL Halation amount
//!DEFAULT 0.0
//!MIN 0.0
//!MAX 0.2
//!STEP 0.005
float HALGAIN;

//!PARAMETER
//!LABEL Halation radius (triads)
//!DEFAULT 6.0
//!MIN 1.0
//!MAX 20.0
//!STEP 0.5
float HALRANGE;

//!PARAMETER
//!LABEL Glitch when the resolution changes by at least
//!DEFAULT 0.1
//!MIN 0.01
//!MAX 1.0
//!STEP 0.01
float RG_THRESH;

//!PARAMETER
//!LABEL Glitch on resolution change
//!DEFAULT 1
//!MIN 0
//!MAX 1
//!STEP 1
int RG_ENABLE;

//!PARAMETER
//!LABEL Shake amplitude
//!DEFAULT 0.25
//!MIN 0.0
//!MAX 1.0
//!STEP 0.01
float RG_SHAKE;

//!PARAMETER
//!LABEL Tilt amplitude
//!DEFAULT 0.2
//!MIN 0.0
//!MAX 1.0
//!STEP 0.01
float RG_TILT;

//!PARAMETER
//!LABEL Wobbling amplitude
//!DEFAULT 0.1
//!MIN 0.0
//!MAX 1.0
//!STEP 0.01
float RG_WOBBLE;

//!PARAMETER
//!LABEL Bars size
//!DEFAULT 0.5
//!MIN 0.0
//!MAX 1.0
//!STEP 0.01
float RG_BAR_SIZE;

//!PARAMETER
//!LABEL Bars smoothness
//!DEFAULT 1.0
//!MIN 0.01
//!MAX 1.0
//!STEP 0.01
float RG_BAR_SMOOTH;

//!PARAMETER
//!LABEL Bars strength
//!DEFAULT 0.6
//!MIN 0.0
//!MAX 1.0
//!STEP 0.01
float RG_BAR_STR;

//!TEXTURE
Texture2D INPUT;

//!TEXTURE
Texture2D OUTPUT;

//!TEXTURE
//!WIDTH INPUT_WIDTH
//!HEIGHT INPUT_HEIGHT
//!FORMAT R8G8B8A8_UNORM
Texture2D Source;

//!TEXTURE
//!WIDTH INPUT_WIDTH * 2
//!HEIGHT INPUT_HEIGHT
//!FORMAT R8G8B8A8_UNORM
Texture2D Raw;

//!TEXTURE
//!WIDTH INPUT_WIDTH * 2
//!HEIGHT INPUT_HEIGHT
//!FORMAT R8G8B8A8_UNORM
Texture2D Signal;

//!TEXTURE
//!WIDTH 2
//!HEIGHT 1
//!FORMAT R8G8B8A8_UNORM
Texture2D SigState;

//!TEXTURE
//!WIDTH INPUT_WIDTH * 2
//!HEIGHT INPUT_HEIGHT
//!FORMAT R8G8B8A8_UNORM
Texture2D Glitch;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT INPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D HBeam;

//!TEXTURE
//!WIDTH 2
//!HEIGHT 256
//!FORMAT R32G32B32A32_FLOAT
Texture2D Sense;

//!TEXTURE
//!WIDTH 2
//!HEIGHT 256
//!FORMAT R32G32B32A32_FLOAT
Texture2D SensePrev;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D Beam;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D After;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D AfterPrev;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D Persist;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D GlowH;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D Glow;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D Residual;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D Spread;

//!TEXTURE
//!WIDTH OUTPUT_WIDTH
//!HEIGHT OUTPUT_HEIGHT
//!FORMAT R16G16B16A16_FLOAT
Texture2D HalH;

//!TEXTURE
//!SOURCE crt-display-osd.png
Texture2D OsdLut;

//!SAMPLER
//!FILTER LINEAR
//!ADDRESS CLAMP
SamplerState samLinear;

//!COMMON

#define FrameCount int(__frameCount)
#define MOD(x, y) ((x) - (y) * floor((x) / (y)))

// The game is drawn at the size of the captured window, the CRT at the output size
float2 game_size() { return float2(GetInputSize()); }
float2 out_size() { return float2(GetOutputSize()); }

float2 signal_size() { return float2(game_size().x * 2.0, game_size().y); }

// Point sampling with clamp of a picture that fills the top left "size" texels
#define FETCH(t, uv, size) t.Load(int3(int2(clamp(floor((uv) * (size)), 0.0, (size) - 1.0)), 0))
// The same, smooth, for textures as large as the output
#define LINEAR_AT(t, uv) t.SampleLevel(samLinear, clamp((uv) * out_size(), 0.5, out_size() - 0.5) * GetOutputPt(), 0)

float get_sw()  { return out_size().x / game_size().x; }

float get_sh()  { return out_size().y / game_size().y; }

float get_ppp() { return PPP > 0.0 ? PPP : clamp(get_sw() * 0.5, 1.0, 2.5); }

float get_maskpp() { return MASKPP > 0.0 ? MASKPP : get_ppp(); }

bool get_phosphor()
{
    return PHOSPHOR < -0.5 ? get_sw() >= 1.5 : PHOSPHOR > 0.5;
}

bool get_pgrid()
{
    return PGRID < -0.5 ? get_sw() > get_ppp() * 6.0 : PGRID > 0.5;
}

float get_blurh()
{
    if (BLURH >= 0.0) return BLURH;
    float r = get_sw() / get_ppp();
    return abs(r - floor(r + 0.5)) < 0.0001 ? 0.0 : 1.5;
}

int get_mask_px()
{
    if (!get_phosphor()) return 0;
    if (CURVE_MASK > 0.5 && CURVE_TYPE > 0) return 0;     // bent stripes
    int m = int(MASK_PIXELS + 0.5);
    if (m == 1) return 0;
    if (m > 1) return m;
    float t = get_sw() / get_ppp();
    if (t < 2.5) return 2;
    return abs(t - floor(t + 0.5)) < 0.01 ? 0 : int(t + 0.5);
}

float get_contrast()
{
    if (CONTRAST > 0.0) return CONTRAST;

    bool grid = get_pgrid() && get_phosphor();
    float inv_area = grid ? 4.0 : 3.0;
    float h_lim = max(inv_area * get_ppp() / get_sw() * 2.5, 1.0);
    float room = max(get_blurh() / 1.25, 1.0);
    float hgrid = get_phosphor() ? min(inv_area, h_lim * room) : 1.0;

    int mp = get_mask_px();
    if (mp == 2) hgrid = 2.0;
    else if (mp > 2) hgrid = 3.0;

    float vgrid = 1.0;
    if (CROMACLEAR > 0.0)
    {
        float tot = max(get_sh() / get_maskpp(), 1.0);
        float black = 0.25 * tot;
        float one = max(1.0 / (1.0 + floor(black) - black), 1.0);
        float v_lim = tot / (1.0 / one + tot - 1.0);
        vgrid = min(1.0 / (1.0 - 0.25 * CROMACLEAR), v_lim);
    }
    return hgrid * vgrid;
}

float3 to_linear(float3 c)
{
    c = saturate(c);
    float3 lin = lerp(c / 12.92, pow(abs((c + 0.055) / 1.055), float3(2.4, 2.4, 2.4)), step(float3(0.04045, 0.04045, 0.04045), c));
    return pow(abs(lin), float3(CRTGAMMA / 2.2, CRTGAMMA / 2.2, CRTGAMMA / 2.2));
}

float3 to_srgb(float3 c)
{
    c = saturate(c);
    float e = 1.0 / 2.4;
    return lerp(c * 12.92, 1.055 * pow(c, float3(e, e, e)) - 0.055, step(float3(0.0031308, 0.0031308, 0.0031308), c));
}

float2 tube_curve(float2 uv)
{
    int type = CURVE_TYPE;
    if (type == 0) return uv;
    float k = CURVE_AMOUNT;
    float2 c = uv * 2.0 - 1.0;
    if (type == 1)          // bulges both ways; edge centers stay in place
        c *= (1.0 + k * dot(c, c)) / (1.0 + k);
    else                    // cylinder: bent left to right, straight up and down
    {
        float x2 = c.x * c.x;
        c *= float2((1.0 + k * x2) / (1.0 + k), 1.0 + k * x2);
    }
    return c * 0.5 + 0.5;
}

float tube_edge(float2 p)
{
    if (CURVE_TYPE == 0) return 1.0;
    float2 size = out_size();
    float r = CURVE_CORNER * min(size.x, size.y);
    float2 q = abs(p - 0.5) * size - (0.5 * size - r);
    float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
    return clamp(0.5 - dist, 0.0, 1.0);
}

float inside(float2 p)
{
    return step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
}

//!PASS 1
//!DESC CopySense
//!STYLE PS
//!IN Sense
//!OUT SensePrev

float4 Pass1(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(2.0, 256.0)) + 0.5, 0.0, 1.0);
    return Sense.Load(int3(int2(pos.xy), 0));
}

//!PASS 2
//!DESC CopyAfter
//!STYLE PS
//!IN After
//!OUT AfterPrev

float4 Pass2(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    return After.Load(int3(int2(pos.xy), 0));
}

//!PASS 3
//!DESC CopySigState
//!STYLE PS
//!IN Signal
//!OUT SigState

float4 Pass3(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(2.0, 1.0)) + 0.5, 0.0, 1.0);
    return Signal.Load(int3(int2(pos.xy), 0));
}

//!PASS 4
//!DESC Game picture
//!STYLE PS
//!IN INPUT
//!OUT Source

float4 Pass4(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetInputSize())) + 0.5, 0.0, 1.0);
    return float4(INPUT.Load(int3(int2(pos.xy), 0)).rgb, 1.0);
}

//!PASS 5
//!DESC Video connection
//!STYLE PS
//!IN Source
//!OUT Raw

float3 original(float2 uv) { return FETCH(Source, uv, game_size()).rgb; }

static const float TAU = 6.28318530718;
#define SPC 8                            // signal samples per carrier cycle

bool is_pal()
{
    int s = TV_STANDARD;
    if (s != 0) return s == 2;
    // automatic: a 50 Hz game, or a picture height only PAL machines use
    float h = game_size().y;
    bool fifty = OriginalFPS > 45.0 && OriginalFPS < 55.0;
    return fifty || (h > 250.0 && h <= 300.0) || (h > 500.0 && h <= 600.0);
}

// SECAM is never chosen automatically
bool is_secam() { return TV_STANDARD == 3; }

float carrier_cycles() { return is_secam() ? 225.0 : is_pal() ? 230.5 : 188.0; }

// hash13 from "Hash without Sine", Copyright (c) 2014 David Hoskins, MIT license
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions: The above copyright
// notice and this permission notice shall be included in all copies or
// substantial portions of the Software. THE SOFTWARE IS PROVIDED "AS IS",
// WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO
// THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
// NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE
// FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
// TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR
// THE USE OR OTHER DEALINGS IN THE SOFTWARE.
float hash(float3 p)
{
    p = frac(p * float3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yxz + 33.33);
    return frac((p.x + p.y) * p.z);
}

float3 to_yuv(float3 c)
{
    float y = dot(c, float3(0.299, 0.587, 0.114));
    return float3(y, 0.492 * (c.b - y), 0.877 * (c.r - y));
}

float3 to_rgb(float3 v)
{
    float r = v.x + v.z / 0.877;
    float b = v.x + v.y / 0.492;
    float g = (v.x - 0.299 * r - 0.114 * b) / 0.587;
    return float3(r, g, b);
}

// x in source pixels, ln = source row
float3 source_yuv(float x, float ln)
{
    float2 size = game_size();
    int2 p = int2(clamp(floor(x), 0.0, size.x - 1.0), clamp(ln, 0.0, size.y - 1.0));
    return to_yuv(Source.Load(int3(p, 0)).rgb);
}

// Pictures this tall are interlaced on a real set
float field_step()
{
    float h = game_size().y;
    return h > 400.0 && h <= 600.0 ? 2.0 : 1.0;
}

// Decodes one line at position x. Returns Y, U, V.
float3 decode(float x, float ln)
{
    bool pal = is_pal();
    bool rf = SIG_TYPE > 5;
    bool secam = is_secam();
    float2 gsize = game_size();
    float cpp = carrier_cycles() / gsize.x;        // carrier cycles per pixel
    float line_step = pal ? 0.75 : 0.5, frame_step = pal ? 0.25 : 0.5;

    // These machines start every line at the same carrier phase
    int machine = pal || secam ? 0 : TV_SYSTEM;
    float width = gsize.x;
    if (!pal && !secam && (TV_PHASE > 2.5 || (TV_PHASE < 0.5 && width < 288.0)))
        line_step = 1.0 / 3.0;
    if (machine == 1)
        cpp = width > 288.0 ? 8.0 / 15.0 : 2.0 / 3.0;           // 6.7 / 5.4 MHz pixels
    else if (machine == 2)
        cpp = width >= 560.0 ? 0.25 : 0.5;                      // 14.3 / 7.2 MHz pixels
    if (machine != 0)
    {
        line_step = 0.0;
        frame_step = 0.0;
    }

    cpp *= TV_CARRIER;
    float frame = TV_CRAWL > 0.5 ? float(FrameCount % 4) : 0.0;
    float step_ = field_step();
    float fline = floor(ln / step_);                      // line within its field
    float field = MOD(ln, step_);
    float start = frac(fline * line_step + field * 0.5 * line_step + frame * frame_step);
    float sw = pal && MOD(fline, 2.0) > 0.5 ? -1.0 : 1.0;         // PAL: V flips on every line
    if (secam)      // phase is reversed on every third line and every other frame
        start = frac((MOD(fline, 3.0) < 0.5 ? 0.5 : 0.0) + 0.5 * MOD(frame, 2.0));
    float err = secam ? 0.0 : radians(TV_HUE);            // FM ignores phase errors

    float lw = floor(TV_LUMAW + 0.5);
    float cw = floor(TV_CHROMAW + 0.5);
    float wide = lw + 2.0;
    int n = int(max(cw, wide)) * SPC / 2;

    // NTSC brightness filter is made narrower on high resolution pictures
    float narrow = pal || secam || machine == 2 ? 0.0 : smoothstep(384.0, 512.0, gsize.x);
    lw *= lerp(1.0, 0.5, narrow);
    wide *= lerp(1.0, 0.5, narrow);        // the sharpness reference too
    float leak = 0.0;

    float y = 0.0, ysum = 0.0, ysoft = 0.0, ssum = 0.0, clean_y = 0.0;
    float2 uv = float2(0.0, 0.0), clean_uv = float2(0.0, 0.0);
    float csum = 0.0;

    [loop] for (int i = -n; i <= n; i++)
    {
        float d = float(i) / float(SPC);                   // in carrier cycles
        float px = x + d / cpp;
        float3 s = source_yuv(px, ln);
        float phase = TAU * (px * cpp + start);
        float2 carrier = float2(sin(phase), sw * cos(phase));
        // SECAM sends color as frequency changes of a small carrier
        float sgn = s.x + (secam ? 0.1 * carrier.x : dot(s.yz, carrier));
        float soft = TV_HFSOFT *
            (0.5 * (source_yuv(px - 0.5, ln).x + source_yuv(px + 0.5, ln).x) - s.x);
        float luma_in = sgn + soft;
        float combed = 0.0;                     // share of color the comb removed
        float chroma_in = secam ? s.x : sgn;
        // Comb filter
        if (!pal && !secam && TV_COMB > 0.0 && ln >= step_ && line_step == 0.5)
        {
            float3 a = source_yuv(px, ln - step_);
            float above = a.x - dot(a.yz, carrier);
            float k = TV_COMB * (1.0 - smoothstep(0.02, 0.2, length(s - a)));
            luma_in = lerp(sgn, 0.5 * (sgn + above), k) + soft;
            combed = k;
            chroma_in = lerp(sgn, 0.5 * (sgn - above), k);
        }
        if (rf && RF_NOISE > 0.0)
        {
            float t = float(FrameCount % 1024);
            float grain = hash(float3(floor(px * cpp * 4.0), ln, t)) - 0.5;
            luma_in += 2.0 * RF_NOISE * grain;
            chroma_in += 2.0 * RF_NOISE * grain;
        }

        // Hann windows a whole number of cycles wide cancel the carrier
        if (abs(d) < 0.5 * lw)
        {
            float w = 0.5 + 0.5 * cos(TAU * d / lw);
            y += luma_in * w;
            clean_y += (s.x + soft) * w;
            ysum += w;
            leak += (1.0 - combed) * dot(s.yz, carrier) * w;
        }
        if (abs(d) < 0.5 * wide)
        {
            float w = 0.5 + 0.5 * cos(TAU * d / wide);
            ysoft += luma_in * w;
            ssum += w;
        }
        if (abs(d) < 0.5 * cw)
        {
            float w = 0.5 + 0.5 * cos(TAU * d / cw);
            float2 reference = float2(sin(phase + err), sw * cos(phase + err));
            uv += 2.0 * chroma_in * reference * w;
            clean_uv += s.yz * w;
            csum += w;
        }
    }

    y -= narrow * leak;
    y /= ysum;
    y += TV_SHARP * (y - ysoft / ssum);
    float soft_y = ysoft / ssum;
    uv /= csum;
    clean_y /= ysum;
    clean_uv /= csum;

    float color = machine == 2 ? min(2.0 * TV_COLOR, 1.0) : TV_COLOR;
    float luma = lerp(clean_y, y, TV_ARTIFACTS);
    if (rf)
        luma = lerp(luma, soft_y, RF_SOFT);       // a little less bandwidth
    return float3(luma, secam ? clean_uv + color * uv : lerp(clean_uv, uv, color));
}

// S-Video and Component keep brightness apart from color
float3 separate(float x, float ln, float cycles, float soft)
{
    float cpp = carrier_cycles() / game_size().x;
    float span = cycles / cpp;                       // color filter width, pixels
    float2 uv = float2(0.0, 0.0);
    float sum = 0.0;
    [loop] for (int i = -12; i <= 12; i++)
    {
        float d = float(i) / 26.0;
        float w = 0.5 + 0.5 * cos(TAU * d);
        uv += source_yuv(x + d * span, ln).yz * w;
        sum += w;
    }
    // the cable also takes some of the finest brightness detail
    float side = 0.5 * (source_yuv(x - 0.5, ln).x + source_yuv(x + 0.5, ln).x);
    return float3(lerp(source_yuv(x, ln).x, side, soft), uv / sum);
}

float3 secam_lines(float3 here, float3 above, float ln)
{
    bool blue = MOD(floor(ln / field_step()), 2.0) < 0.5;
    return float3(here.x, blue ? here.y : above.y, blue ? above.z : here.z);
}

// "SECAM fire"
float secam_flare(float x, float ln, bool rf)
{
    float amount = SECAM_FIRE;
    float often = rf ? 0.7 : 0.3;
    float bright = rf ? 0.65 : 0.35;
    if (amount <= 0.0) return 0.0;
    float t = float((FrameCount / 2) % 512);
    float total = 0.0;
    float first = floor(x);

    [loop] for (int k = 0; k <= 36; k++)
    {
        float p = first - float(k);             // where a flare may have started
        if (p < 1.0) break;
        float3 jump = source_yuv(p, ln) - source_yuv(p - 1.0, ln);
        float edge = smoothstep(0.25, 0.7, length(jump));
        if (edge <= 0.0) continue;
        if (hash(float3(p, ln, t)) > edge * min(1.5 * amount * often, 0.8)) continue;

        float len = SECAM_FIRELEN * (0.3 + 1.2 * hash(float3(p + 17.0, ln, t)));
        float d = x - p;
        if (d > len) continue;
        float strength = 0.25 + 0.5 * hash(float3(p, ln + 31.0, t));
        float polarity = hash(float3(p + 5.0, ln + 7.0, t)) < 0.85 ? 1.0 : -0.6;
        float flare = polarity * strength * exp(-2.5 * d / len) * smoothstep(0.0, 0.5, d);
        if (abs(flare) > abs(total)) total = flare;
    }
    return total * min(2.0 * amount + 0.4, 1.0) * bright;
}

float2 secam_fire(float x, float ln, float above, bool rf)
{
    float here = 0.0;
    float prev = 0.0;
    [loop] for (int k = 0; k < 2; k++)
    {
        float f = secam_flare(x, k == 0 ? ln : above, rf);
        if (k == 0) here = f; else prev = f;
    }
    return MOD(floor(ln / field_step()), 2.0) < 0.5 ? float2(here, prev) : float2(prev, here);
}

float3 picture(float2 tc)
{
    float2 gsize = game_size();
    float x = tc.x * gsize.x;
    float ln = floor(tc.y * gsize.y);
    int type = SIG_STAGE ? SIG_TYPE : 0;
    float step_ = field_step();
    float prev = ln >= step_ ? ln - step_ : ln + step_;     // line above in the same field
    float row = (ln + 0.5) / gsize.y;

    if (type == 0)          // RGB: untouched
        return original(float2(tc.x, row));
    if (type == 1 || type == 2)   // VGA and SCART: RGB through a cable
    {
        float o = 0.5 / gsize.x;
        float3 mid = original(float2(tc.x, row));
        float3 side = 0.5 * (original(float2(tc.x - o, row)) + original(float2(tc.x + o, row)));
        return lerp(mid, side, type == 1 ? VGA_SOFT : SCART_SOFT);
    }

    bool secam = is_secam();
    // SECAM needs the line above; so does the PAL delay line on Composite/RF
    bool second = secam ? type >= 4 : (type >= 5 && is_pal() && TV_DELAYLINE > 0.5);
    float cycles = type == 3 ? 1.0 : floor(TV_CHROMAW + 0.5);
    float3 v = float3(0.0, 0.0, 0.0);
    float3 v2 = float3(0.0, 0.0, 0.0);
    int count = second ? 2 : 1;
    [loop] for (int k = 0; k < count; k++)
    {
        float l = k == 0 ? ln : prev;
        float3 r = float3(0.0, 0.0, 0.0);
        if (type <= 4)
            r = separate(x, l, cycles, type == 3 ? COMPONENT_SOFT : SVIDEO_SOFT);
        else
            r = decode(x, l);
        if (k == 0) v = r; else v2 = r;
    }
    if (secam && type >= 4)
    {
        v = secam_lines(v, v2, ln);
        if (type >= 5)
            v.yz += secam_fire(x, ln, prev, type == 6);
    }
    else if (type == 4)
    {
        float a = radians(TV_HUE);
        v.yz = float2(cos(a) * v.y - sin(a) * v.z, sin(a) * v.y + cos(a) * v.z);
    }
    else if (second)
        v.yz = 0.5 * (v.yz + v2.yz);
    v.yz *= TV_SAT;
    return saturate(to_rgb(v));
}


float4 Pass5(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetInputSize().x * 2, GetInputSize().y)) + 0.5, 0.0, 1.0);
    float2 size = signal_size();
    if (pos.x >= size.x || pos.y >= size.y) return float4(0.0, 0.0, 0.0, 0.0);
    float2 tc = pos.xy / size;

    int type = SIG_TYPE;
    float3 col = picture(tc);

    return float4(col, 1.0);
}

//!PASS 6
//!DESC On-screen text
//!STYLE PS
//!IN Raw, SigState, SensePrev, OsdLut
//!OUT Signal

bool is_pal()
{
    int s = TV_STANDARD;
    if (s != 0) return s == 2;
    // automatic: a 50 Hz game, or a picture height only PAL machines use
    float h = game_size().y;
    bool fifty = OriginalFPS > 45.0 && OriginalFPS < 55.0;
    return fifty || (h > 250.0 && h <= 300.0) || (h > 500.0 && h <= 600.0);
}

bool is_secam() { return TV_STANDARD == 3; }

bool rate_changed()
{
    float old = SensePrev.Load(int3(int2(0, 1), 0)).g;
    return old > 1.0 && abs(OriginalFPS - old) > 5.0;
}

// --- On-screen text ---------------------------------------------------------
// The 5x7 font, its outline and the words are a lookup table
// (crt-display-osd.png in the Textures folder), built from the original tables.
float digit_count(float v) { return v > 999.5 ? 4.0 : v > 99.5 ? 3.0 : v > 9.5 ? 2.0 : 1.0; }

int digit_char(float v, float digits, float k)
{
    float e = digits - 1.0 - k;
    float div = e < 0.5 ? 1.0 : e < 1.5 ? 10.0 : e < 2.5 ? 100.0 : 1000.0;
    return 18 + int(MOD(floor((v + 0.5) / div), 10.0) + 0.5);      // 18 = "0"
}

// Character at position "at" of "640X480 60HZ", -1 = blank
int info_char(float at)
{
    if (at > 15.5) return -1;
    float2 size = game_size();
    float dw = digit_count(size.x), dh = digit_count(size.y);
    int ch = -1;
    if (at < dw - 0.5) ch = digit_char(size.x, dw, at);
    else if (at < dw + 0.5) ch = 28;
    else if (at < dw + dh + 0.5) ch = digit_char(size.y, dh, at - dw - 1.0);
    else if (OriginalFPS > 1.0)
    {
        float fps = floor(OriginalFPS + 0.5);
        float df = digit_count(fps);
        float k = at - (dw + dh + 2.0);
        if (k > -0.5 && k < df - 0.5) ch = digit_char(fps, df, k);
        else if (abs(k - df) < 0.5) ch = 29;
        else if (abs(k - df - 1.0) < 0.5) ch = 30;
    }
    return ch;
}

int word_char(float at, int word)
{
    if (at > 8.5) return -1;
    return int(OsdLut.Load(int3(int2(int(at), 16 + word), 0)).r * 255.0 + 0.5) - 1;
}

// 1 = text, 0 = its black outline, -1 = picture
int osd_pixel(int type, float2 tc)
{
    float2 gsize = game_size();
    float2 cell = max(floor(gsize / float2(256.0, 200.0)), 1.0);
    float2 p = floor(tc * gsize / cell) - float2(19.0, 15.0);   // position, outline included
    if (p.x < 0.0 || p.y < 0.0 || p.x > 193.0 || p.y > 51.0) return -1;

    float row = floor((p.y + 0.5) / 18.0), at = floor((p.x + 0.5) / 12.0);
    float ly = p.y - row * 18.0, lx = p.x - at * 12.0;
    if (ly > 15.5) return -1;

    bool coded = type >= 4;
    int standard = is_secam() ? 9 : is_pal() ? 8 : 7;
    int ch = -1;
    if (row < 0.5)
        ch = word_char(at, coded ? standard : type);
    else if (coded && row < 1.5)
        ch = word_char(at, type);
    else if (row < (coded ? 2.5 : 1.5))
        ch = info_char(at);
    if (ch < 0) return -1;

    float v = OsdLut.Load(int3(int2(ch * 12 + int(lx), int(ly)), 0)).r;
    return v > 0.75 ? 1 : v > 0.25 ? 0 : -1;
}


float4 Pass6(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetInputSize().x * 2, GetInputSize().y)) + 0.5, 0.0, 1.0);
    float2 size = signal_size();
    if (pos.x >= size.x || pos.y >= size.y) return float4(0.0, 0.0, 0.0, 0.0);
    float2 tc = pos.xy / size;

    int type = SIG_TYPE;
    float3 col = Raw.Load(int3(int2(pos.xy), 0)).rgb;

    // Two values are kept from frame to frame in the alpha channel of the two
    // top left pixels: which mode was shown, and for how many frames.
    int2 px = int2(pos.xy);
    float mode = float(1 + type * 4 + (is_secam() ? 2 : is_pal() ? 1 : 0));
    float old_mode = floor(SigState.Load(int3(int2(0, 0), 0)).a * 255.0 + 0.5);
    float age = floor(SigState.Load(int3(int2(1, 0), 0)).a * 255.0 + 0.5);
    // a new resolution or frame rate shows the text again too
    float2 old_size = SensePrev.Load(int3(int2(0, 0), 0)).gb;
    float2 diff = abs(old_size - game_size());
    bool source_changed = old_size.x > 0.5 && (diff.x > 1.5 || diff.y > 1.5 || rate_changed());
    age = old_mode == mode && !source_changed ? min(age + 1.0, 255.0) : 0.0;

    if (SIG_STAGE && OSD > 0.5 && age < min(OSD_TIME * 60.0, 255.0))
    {
        int o = osd_pixel(type, tc);
        if (o >= 0) col = o == 1 ? float3(0.1, 1.0, 0.2) : float3(0.0, 0.0, 0.0);
    }

    float a = 1.0;
    if (px.y == 0 && px.x == 0) a = mode / 255.0;
    if (px.y == 0 && px.x == 1) a = age / 255.0;
    return float4(col, a);
}

//!PASS 7
//!DESC Resolution switch glitch
//!STYLE PS
//!IN Signal, SensePrev
//!OUT Glitch

bool rate_changed()
{
    float old = SensePrev.Load(int3(int2(0, 1), 0)).g;
    return old > 1.0 && abs(OriginalFPS - old) > 5.0;
}

float3 res_state(float2 size)
{
    float3 old = SensePrev.Load(int3(int2(0, 0), 0)).gba;
    float age = 0.0;    // fresh textures: the effect was just (re)loaded, which is
                        // what changing the resolution definitions does
    if (old.x > 0.5 && old.y > 0.5 && old.z > -0.5)
    {
        float2 change = abs(size - old.xy) / size;
        bool changed = max(change.x, change.y) > RG_THRESH || rate_changed();
        age = changed ? 0.0 : min(old.z + 1.0, 1000.0);
    }
    return float3(size, age);
}

float pick(int i, float a, float b, float c, float d, float e)
{
    return i == 0 ? a : i == 1 ? b : i == 2 ? c : i == 3 ? d : e;
}

float4 Pass7(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetInputSize().x * 2, GetInputSize().y)) + 0.5, 0.0, 1.0);
    float2 size = signal_size();
    if (pos.x >= size.x || pos.y >= size.y) return float4(0.0, 0.0, 0.0, 0.0);
    float2 tc = pos.xy / size;

    // Starts one frame late: a still picture that is drawn only once stays clean
    int age = int(res_state(game_size()).z + 0.5) - 1;
    if (RG_ENABLE < 0.5 || age < 0 || age > 4)
        return float4(FETCH(Signal, tc, size).rgb, 1.0);

    float rx = RG_TILT * 0.2 * pick(age, 1.0, -1.0, 0.5, -0.5, 0.25);
    float2 co = tc / (1.0 - rx * tc.y);
    bool outside = co.x > 1.0 || co.y > 1.0;               // uncovered by the tilt
    co.y += RG_SHAKE * pick(age, 0.5, -1.0, 0.5, -0.5, 0.25);

    float barsize = RG_SHAKE * RG_BAR_SIZE;
    float past = co.y > 1.0 ? co.y - 1.0 : -co.y;
    float bar = 0.0;
    if (past > 0.0 && past < barsize)
        bar = pow(abs(sin(3.141592653589793 * past / barsize)), RG_BAR_SMOOTH) * RG_BAR_STR;

    co.x += sin(co.y * 20.0 + float(FrameCount) * 0.01) * RG_WOBBLE * pick(age, 0.001, 0.01, 0.1, 0.01, 0.001);

    float3 col = float3(0.0, 0.0, 0.0);
    if (co.x >= 0.0 && co.x <= 1.0 && co.y >= 0.0 && co.y <= 1.0)
        col = FETCH(Signal, co, size).rgb;
    col += bar * RG_BAR_STR;
    return float4(outside ? float3(0.0, 0.0, 0.0) : col, 1.0);
}

//!PASS 8
//!DESC Horizontal beam
//!STYLE PS
//!IN Glitch
//!OUT HBeam

float bicubic(float x)
{
    x = abs(x);
    if (x < 1.0) return (7.0 * x * x * x - 12.0 * x * x + 16.0 / 3.0) / 6.0;
    if (x < 2.0) return (-7.0 / 3.0 * x * x * x + 12.0 * x * x - 20.0 * x + 32.0 / 3.0) / 6.0;
    return 0.0;
}

float3 gun_smear(float x, float3 col, float row, float2 size)    // x: source pixels, centers at integers
{
    if (GUN_SMEAR <= 0.0) return col;
    float len = GUN_LENGTH * size.x / game_size().x;
    float start = x - 3.0 * len;
    float first = floor(x + 0.5);          // pixel under the beam
    int count = int(ceil(3.0 * len)) + 1;
    float3 tail = float3(0.0, 0.0, 0.0);

    [loop] for (int i = 0; i < count; i++)
    {
        float n = first - float(i);
        float lo = max(n - 0.5, start);
        float hi = min(n + 0.5, x);
        if (hi <= lo) continue;
        float w = exp((hi - x) / len) - exp((lo - x) / len);
        float3 s = to_linear(FETCH(Glitch, float2((n + 0.5) / size.x, row), signal_size()).rgb);
        tail += max(s - GUN_THRESH, 0.0) / (1.0 - GUN_THRESH) * w;
    }
    tail /= 1.0 - exp(-3.0);
    return col + GUN_SMEAR * max(tail - col, 0.0);
}

float4 Pass8(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize().x, GetInputSize().y)) + 0.5, 0.0, 1.0);
    // the plain preset reads the picture at its own width
    float2 size = SIG_STAGE ? signal_size() : game_size();
    if (pos.y >= size.y) return float4(0.0, 0.0, 0.0, 0.0);
    float row = pos.y / size.y;
    float tx = pos.x / out_size().x;

    float ratio = size.x / game_size().x;
    float x = tx * size.x - 0.5;
    float base = floor(x);
    bool lowpass = CUTOFF < 1.0;
    float3 acc = float3(0.0, 0.0, 0.0);
    float sum = 0.0;

    int reach = int(ceil(2.0 * ratio));
    [loop] for (int i = -reach - 1; i <= reach + 2; i++)
    {
        float p = base + float(i);
        float d = (p - x) / ratio;               // in game pixels
        float3 c = FETCH(Glitch, float2((p + 0.5) / size.x, row), signal_size()).rgb;
        float w;
        if (lowpass)
            w = bicubic(d * 1.5 * CUTOFF);   // filtered in gamma space
        else
        {
            float t = d * SHARPH;
            w = exp2(-10.0 * t * t);
            c = to_linear(c);
        }
        acc += c * w;
        sum += w;
    }
    acc /= sum;
    float3 col = lowpass ? to_linear(acc) : max(acc, 0.0);
    return float4(gun_smear(x, col, row, size), 1.0);
}

//!PASS 9
//!DESC Flyback sensor
//!STYLE PS
//!IN Source, SensePrev
//!OUT Sense

float3 original(float2 uv) { return FETCH(Source, uv, game_size()).rgb; }

bool rate_changed()
{
    float old = SensePrev.Load(int3(int2(0, 1), 0)).g;
    return old > 1.0 && abs(OriginalFPS - old) > 5.0;
}

float3 res_state(float2 size)
{
    float3 old = SensePrev.Load(int3(int2(0, 0), 0)).gba;
    float age = 0.0;    // fresh textures: the effect was just (re)loaded, which is
                        // what changing the resolution definitions does
    if (old.x > 0.5 && old.y > 0.5 && old.z > -0.5)
    {
        float2 change = abs(size - old.xy) / size;
        bool changed = max(change.x, change.y) > RG_THRESH || rate_changed();
        age = changed ? 0.0 : min(old.z + 1.0, 1000.0);
    }
    return float3(size, age);
}

float lum(float2 tc)
{
    float3 c = pow(abs(original(tc)), float3(2.2, 2.2, 2.2));
    return dot(c, float3(0.299, 0.587, 0.114));
}

float4 Pass9(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(2.0, 256.0)) + 0.5, 0.0, 1.0);
    float2 tc = pos.xy / float2(2.0, 256.0);
    float load = 0.0;
    float sum = 0.0;

    if (tc.x < 0.5)
    {
        float tau = FB_RECOVERY / 100.0;
        [loop] for (int k = 0; k < 16; k++)
        {
            float d = float(k) * tau / 5.0;          // covers 3 time constants
            float w = exp(-d / tau);
            float y = max(tc.y - d, 0.0);
            float row = 0.0;
            [loop] for (int i = 0; i < 32; i++)
                row += lum(float2((float(i) + 0.5) / 32.0, y));
            load += w * row / 32.0;
            sum += w;
        }
    }
    else
    {
        [loop] for (int j = 0; j < 16; j++)
        [loop] for (int i = 0; i < 16; i++)
            load += lum((float2(i, j) + 0.5) / 16.0);
        sum = 256.0;
    }

    load = sqrt(load / sum);    // more sensitive to medium brightness
    if (SensePrev.Load(int3(0, 0, 0)).g > 0.5)
        load = lerp(load, SensePrev.Load(int3(int2(pos.xy), 0)).r, FB_SMOOTH);
    float4 result = float4(load, res_state(game_size()));
    if (int(pos.y) == 1) result.g = OriginalFPS;
    return result;
}

//!PASS 10
//!DESC Scanlines and mask
//!STYLE PS
//!IN HBeam, Sense
//!OUT Beam

float sense_row(float y)
{
    float p = clamp(y * 256.0 - 0.5, 0.0, 255.0);
    float a = Sense.Load(int3(int2(0, int(p)), 0)).r;
    float b = Sense.Load(int3(int2(0, int(min(floor(p) + 1.0, 255.0))), 0)).r;
    return lerp(a, b, frac(p));
}

float sense_picture() { return Sense.Load(int3(int2(1, 128), 0)).r; }

float2 flyback_warp(float2 uv)
{
    float picture = sense_picture();
    float size = 1.0 + FB_BLOOM / 100.0 * (picture - FB_PIVOT);
    float y = (uv.y - 0.5) / size + 0.5;
    float excess = sense_row(y) - picture;
    float width = size * (1.0 + FB_LINE / 100.0 * excess);
    float x = (uv.x - 0.5) / width + 0.5 - FB_BEND / 100.0 * excess;
    return float2(x, y);
}

float3 line_color(float ln, float step_, float field, float2 warped)
{
    float2 gsize = game_size();
    ln = ln * step_ + field;
    int row = int(clamp(ln, 0.0, gsize.y - 1.0));
    // Blend the two nearest columns
    float x = warped.x * out_size().x - 0.5;    // HBEAM is as wide as the output
    int x0 = int(clamp(floor(x), 0.0, float(int(out_size().x) - 1)));
    int x1 = int(clamp(floor(x) + 1.0, 0.0, float(int(out_size().x) - 1)));
    float3 c = lerp(HBeam.Load(int3(int2(x0, row), 0)).rgb,
                    HBeam.Load(int3(int2(x1, row), 0)).rgb, frac(x));

    // raised black level while the picture is bright
    float k = FB_CRUSH * sense_picture();
    if (k > 0.0)
    {
        float g = 1.0 / 2.2;
        c = pow(abs(max(pow(abs(c), float3(g, g, g)) - k, 0.0) / (1.0 - k)), float3(2.2, 2.2, 2.2));
    }
    return c;
}

float beam(float bp, int ch, float step_, float field, float2 warped)
{
    float lines = floor(game_size().y / step_);
    int ssy = int(min(floor(SCANDIST * 7.0 + 0.5), 13.0));
    int rad = int(clamp(floor((float(ssy) / SCANDIST - 1.0) * 0.5 + 0.5), 0.0, 3.0));
    float center = float((ssy - 7) - (ssy - 7) / 2) + 3.5;   // in sub-lines
    float vblur = SHARPV * SCANDIST / float(ssy - rad);
    float s = vblur < 1.0 ? 0.3003 / vblur : 0.0;             // gauss, a1 = 80
    float foot = float(ssy) / (get_sh() * step_);             // output pixel height
    float sigma = sqrt(s * s + foot * foot / 12.0);
    // slightly softer beam where scanlines would beat against screen pixels
    float pitch = get_sh() * step_;                           // pixels per scanline
    float uneven = max(smoothstep(0.02, 0.15, abs(pitch - floor(pitch + 0.5))),
                       1.0 - smoothstep(2.0, 3.0, pitch));
    uneven *= 1.0 - smoothstep(3.0, 4.5, pitch);              // wide pitches do not beat
    float soft = ANTIMOIRE * uneven * 0.5 * foot;
    sigma = sqrt(sigma * sigma + soft * soft);
    float part = 1.0 / float(rad * 2 + 1);
    float first = floor(bp);
    float total = 0.0;

    [loop] for (int l = -1; l <= 1; l++)
    {
        float cur = first + float(l);
        if (cur < 0.0 || cur >= lines) continue;
        float3 lc = line_color(cur, step_, field, warped);
        float v = ch == 0 ? lc.r : ch == 1 ? lc.g : lc.b;
        float ysub = (bp - cur) * float(ssy);
        float lo = 0.0;

        // The brighter the pixel, the wider the beam.
        [loop] for (int k = 0; k <= rad; k++)
        {
            float hi = k == rad ? 1.0 : pow(float(2 * k + 1) * part, 1.0 / BEAMSHAPE);
            float z = clamp(v - lo, 0.0, hi - lo) * (k == 0 ? 1.0 : 0.5);
            lo = hi;
            float a = (ysub - center - float(k)) / sigma;
            float g = exp(-0.5 * a * a);
            if (k > 0)
            {
                float b = (ysub - center + float(k)) / sigma;
                g += exp(-0.5 * b * b);
            }
            total += z * g;
        }
    }
    return total * float(ssy) / (sigma * 2.5066283);
}

float3 field_color(float fp, float step_, float field, float2 warped)
{
    float sh = get_sh() * step_;               // output pixels per scanline
    float voff = VOFF > -0.5 ? VOFF : (abs(sh - 3.0) < 0.001 ? 0.25 : 0.5);
    float center_dst = sh * 0.5 + voff;
    float shift = (floor(center_dst + 0.5) - center_dst) / sh;
    float p = step_ > 1.0 ? (fp - field + 0.5) / step_ : fp;
    p += shift;
    float3 res = float3(0.0, 0.0, 0.0);
    [loop] for (int ch = 0; ch < 3; ch++)
    {
        float v = beam(p + VCS * float(1 - ch), ch, step_, field, warped);
        if (ch == 0) res.r = v;
        else if (ch == 1) res.g = v;
        else res.b = v;
    }
    return res;
}

float stripe_int(float x, float start, float w)
{
    return floor(x) * w + clamp(frac(x) - start, 0.0, w);
}

float bar_int(float y)
{
    return floor(y) * 0.25 + min(frac(y), 0.25);
}

float4 Pass10(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float2 tc = pos.xy / out_size();
    float2 gsize = game_size();
    float sh = get_sh();
    float2 face = tube_curve(tc);
    float2 warped = flyback_warp(face);    // where the beam reads; the mask does not move
    float2 mask_uv = CURVE_MASK > 0.5 ? face : tc;
    float bp = warped.y * gsize.y;
    float screen_pos = mask_uv.y * gsize.y;
    float h = gsize.y;
    bool interlaced = INTERLACE < -0.5 ? (h > 400.0 && h <= 600.0) : INTERLACE > 0.5;

    float step_ = interlaced ? 2.0 : 1.0;
    float field = interlaced ? MOD(float(FrameCount % 2) + FIELDORDER, 2.0) : 0.0;
    int passes = interlaced && DEFLICKER > 0.0 ? 2 : 1;
    float3 col = float3(0.0, 0.0, 0.0);
    [loop] for (int k = 0; k < passes; k++)
    {
        float3 c = field_color(bp, step_, k == 0 ? field : 1.0 - field, warped);
        if (k == 0) col = c;
        else col = lerp(col, 0.5 * (col + c), DEFLICKER);
    }

    // Aperture grille, Cromaclear bars and final horizontal blur
    bool phosphor = get_phosphor();
    float ppp = get_ppp();
    float maskpp = get_maskpp();
    float stripe = 1.0 / 3.0 - (phosphor && get_pgrid() ? 1.0 / 12.0 : 0.0);
    float sigma = 0.321 * get_blurh();               // output pixels
    float dx = ppp / get_sw();                       // one output pixel, in triads
    float x = mask_uv.x * gsize.x * ppp;
    int n = sigma > 0.0 ? 8 : 0;
    int mp = get_mask_px();
    if (mp > 0)
    {
        // stripes locked to the screen pixels, not blurred
        n = 0;
        dx = 1.0 / float(mp);
        x = pos.x * dx;
        stripe = 1.0 / 3.0;
    }
    float3 mask = float3(0.0, 0.0, 0.0);
    float sum = 0.0;

    [loop] for (int i = -n; i <= n; i++)
    {
        float t = n > 0 ? float(i) * 3.0 / float(n) : 0.0;
        float w = exp(-0.5 * t * t);
        float xs = x + t * sigma * dx;
        float3 m = float3(1.0, 1.0, 1.0);
        if (mp == 2)
            m = MOD(floor(pos.x), 2.0) < 0.5 ? float3(1.0, 0.0, 1.0) : float3(0.0, 1.0, 0.0);
        else if (phosphor)
        {
            float a = xs - 0.5 * dx;
            float b = xs + 0.5 * dx;
            m.r = (stripe_int(b, 0.0, stripe) - stripe_int(a, 0.0, stripe)) / dx;
            m.g = (stripe_int(b, 1.0 / 3.0, stripe) - stripe_int(a, 1.0 / 3.0, stripe)) / dx;
            m.b = (stripe_int(b, 2.0 / 3.0, stripe) - stripe_int(a, 2.0 / 3.0, stripe)) / dx;
        }
        if (mp > 0)     // softer stripes, same average
        {
            float avg = mp == 2 ? 0.5 : 1.0 / 3.0;
            m = lerp(float3(avg, avg, avg), m, MASK_DEPTH);
        }
        if (CROMACLEAR > 0.0)
        {
            float odd = MOD(floor(xs), 2.0);
            float y = screen_pos * maskpp - 0.25 - 0.5 * odd;
            float bh = maskpp / sh;
            float cover = (bar_int(y + 0.5 * bh) - bar_int(y - 0.5 * bh)) / bh;
            m *= 1.0 - CROMACLEAR * cover;
        }
        mask += m * w;
        sum += w;
    }

    col *= mask / sum * get_contrast() * inside(warped) * tube_edge(face);
    col.b *= GAINB;
    return float4(col, 1.0);       // may exceed 1.0, handled by the spread pass
}

//!PASS 11
//!DESC Persistence
//!STYLE PS
//!IN Beam, AfterPrev
//!OUT After

float4 Pass11(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float3 cur = saturate(Beam.Load(int3(int2(pos.xy), 0)).rgb);
    float4 old = AfterPrev.Load(int3(int2(pos.xy), 0));
    float3 weights = float3(0.299, 0.587, 0.114);

    float t = old.a + 1.0;
    float left = t > 1023.0 ? 0.0 : dot(old.rgb, weights) * pow(t, -PPOWER);

    return dot(cur, weights) >= left ? float4(cur, 1.0) : float4(old.rgb, t);
}

//!PASS 12
//!DESC Persistence mix
//!STYLE PS
//!IN Beam, AfterPrev
//!OUT Persist

float4 Pass12(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float3 col = Beam.Load(int3(int2(pos.xy), 0)).rgb;
    float4 old = AfterPrev.Load(int3(int2(pos.xy), 0));
    col += old.rgb * PAMP * pow(max(old.a, 1.0), -PPOWER);
    return float4(col, 1.0);
}

//!PASS 13
//!DESC Glow across
//!STYLE PS
//!IN Persist
//!OUT GlowH

float4 Pass13(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    if (GLOWGAIN <= 0.0) return float4(0.0, 0.0, 0.0, 0.0);

    float sigma = 0.321 * GLOWH / get_ppp() * get_sw();    // output pixels
    float stp = 3.0 * sigma / 24.0;
    float3 acc = float3(0.0, 0.0, 0.0);
    float sum = 0.0;
    float2 tc = pos.xy / out_size();

    [loop] for (int i = -24; i <= 24; i++)
    {
        float g = float(i) / 8.0;
        float w = exp(-0.5 * g * g);
        acc += LINEAR_AT(Persist, tc + float2(float(i) * stp / out_size().x, 0.0)).rgb * w;
        sum += w;
    }
    return float4(acc / sum, 1.0);
}

//!PASS 14
//!DESC Glow down
//!STYLE PS
//!IN Persist, GlowH
//!OUT Glow

float4 Pass14(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float3 col = Persist.Load(int3(int2(pos.xy), 0)).rgb;
    float2 tc = pos.xy / out_size();

    if (GLOWGAIN > 0.0 && (GLOWH > 0.0 || GLOWV > 0.0))
    {
        float sigma = 0.321 * GLOWV * get_sh();   // output pixels
        float stp = 3.0 * sigma / 16.0;
        float3 acc = float3(0.0, 0.0, 0.0);
        float sum = 0.0;
        [loop] for (int i = -16; i <= 16; i++)
        {
            float g = float(i) * 3.0 / 16.0;
            float w = exp(-0.5 * g * g);
            acc += LINEAR_AT(GlowH, tc + float2(0.0, float(i) * stp / out_size().y)).rgb * w;
            sum += w;
        }
        float3 sens = float3(GLOWSENS, GLOWSENS, GLOWSENS);
        float3 blurred = pow(saturate(acc / sum), sens);
        float3 own = pow(saturate(col), sens);
        col += GLOWGAIN * max(blurred - own, 0.0);
    }
    return float4(col, 1.0);
}

//!PASS 15
//!DESC Spread 1
//!STYLE PS
//!IN Glow
//!OUT Residual

float3 clip_value(float3 x)
{
    if (SOFTCLIP <= 0.0) return min(x, 1.0);
    float e = 1.0 / SOFTCLIP;
    float3 p = pow(abs(max(x, 0.0)), float3(e, e, e));
    return pow(abs(1.0 - 2.0 / (exp(min(p * 2.0, 60.0)) + 1.0)), float3(SOFTCLIP, SOFTCLIP, SOFTCLIP));
}

float3 glow_at(int2 p)
{
    return Glow.Load(int3(clamp(p, int2(0, 0), int2(int(out_size().x) - 1, int(out_size().y) - 1)), 0)).rgb;
}

float4 Pass15(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float3 r = float3(0.0, 0.0, 0.0);
    [loop] for (int j = -1; j <= 1; j++)
    [loop] for (int i = -1; i <= 1; i++)
    {
        float3 raw = glow_at(int2(pos.xy) + int2(i, j));
        r += max(raw - clip_value(raw), 0.0);
    }
    return float4(r / 9.0, 1.0);
}

//!PASS 16
//!DESC Spread 2
//!STYLE PS
//!IN Glow, Residual
//!OUT Spread

float3 clip_value(float3 x)
{
    if (SOFTCLIP <= 0.0) return min(x, 1.0);
    float e = 1.0 / SOFTCLIP;
    float3 p = pow(abs(max(x, 0.0)), float3(e, e, e));
    return pow(abs(1.0 - 2.0 / (exp(min(p * 2.0, 60.0)) + 1.0)), float3(SOFTCLIP, SOFTCLIP, SOFTCLIP));
}

float3 glow_at(int2 p)
{
    return Glow.Load(int3(clamp(p, int2(0, 0), int2(int(out_size().x) - 1, int(out_size().y) - 1)), 0)).rgb;
}

float4 Pass16(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    int2 here = int2(pos.xy);
    int2 last = int2(int(out_size().x) - 1, int(out_size().y) - 1);
    float3 second = float3(0.0, 0.0, 0.0);
    [loop] for (int y = -1; y <= 1; y++)
    [loop] for (int x = -1; x <= 1; x++)
    {
        int2 p = clamp(here + int2(x, y), int2(0, 0), last);
        float3 r = Residual.Load(int3(p, 0)).rgb;
        second += max(r - (1.0 - clip_value(glow_at(p))), 0.0);
    }
    float3 col = min(clip_value(glow_at(here)) + Residual.Load(int3(here, 0)).rgb, 1.0);
    return float4(min(col + second / 9.0, 1.0), 1.0);
}

//!PASS 17
//!DESC Halation across
//!STYLE PS
//!IN Spread
//!OUT HalH

float hal_sigma()
{
    float rad = floor(HALRANGE * sqrt(get_sw() * get_sh() / (get_ppp() * get_maskpp())) + 0.5);
    float r = max(rad - 1.0, 0.0);
    return sqrt(r * (r + 1.0));
}

float3 hal_blur(Texture2D<float4> tex, float2 tc, float2 axis)
{
    float stp = 3.0 * hal_sigma() / 24.0;
    float3 acc = float3(0.0, 0.0, 0.0);
    float sum = 0.0;
    [loop] for (int i = -24; i <= 24; i++)
    {
        float g = float(i) / 8.0;
        float w = exp(-0.5 * g * g);
        acc += LINEAR_AT(tex, tc + axis * float(i) * stp).rgb * w;
        sum += w;
    }
    return acc / sum;
}

float4 Pass17(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float3 c = float3(0.0, 0.0, 0.0);
    if (HALGAIN > 0.0)
        c = hal_blur(Spread, pos.xy / out_size(), float2(1.0 / out_size().x, 0.0));
    return float4(c, 1.0);
}

//!PASS 18
//!DESC Screen
//!STYLE PS
//!IN Spread, HalH, Source, Sense
//!OUT OUTPUT

float3 original(float2 uv) { return FETCH(Source, uv, game_size()).rgb; }

float sense_row(float y)
{
    float p = clamp(y * 256.0 - 0.5, 0.0, 255.0);
    float a = Sense.Load(int3(int2(0, int(p)), 0)).r;
    float b = Sense.Load(int3(int2(0, int(min(floor(p) + 1.0, 255.0))), 0)).r;
    return lerp(a, b, frac(p));
}

float sense_picture() { return Sense.Load(int3(int2(1, 128), 0)).r; }

float2 flyback_warp(float2 uv)
{
    float picture = sense_picture();
    float size = 1.0 + FB_BLOOM / 100.0 * (picture - FB_PIVOT);
    float y = (uv.y - 0.5) / size + 0.5;
    float excess = sense_row(y) - picture;
    float width = size * (1.0 + FB_LINE / 100.0 * excess);
    float x = (uv.x - 0.5) / width + 0.5 - FB_BEND / 100.0 * excess;
    return float2(x, y);
}

float hal_sigma()
{
    float rad = floor(HALRANGE * sqrt(get_sw() * get_sh() / (get_ppp() * get_maskpp())) + 0.5);
    float r = max(rad - 1.0, 0.0);
    return sqrt(r * (r + 1.0));
}

float3 hal_blur(Texture2D<float4> tex, float2 tc, float2 axis)
{
    float stp = 3.0 * hal_sigma() / 24.0;
    float3 acc = float3(0.0, 0.0, 0.0);
    float sum = 0.0;
    [loop] for (int i = -24; i <= 24; i++)
    {
        float g = float(i) / 8.0;
        float w = exp(-0.5 * g * g);
        acc += LINEAR_AT(tex, tc + axis * float(i) * stp).rgb * w;
        sum += w;
    }
    return acc / sum;
}

float4 Pass18(float2 tex_pos)
{
    float4 pos = float4(floor(tex_pos * float2(GetOutputSize())) + 0.5, 0.0, 1.0);
    float2 local = pos.xy;
    float2 tc = local / out_size();

    float3 col = Spread.Load(int3(int2(local), 0)).rgb;
    if (HALGAIN > 0.0)
        col = min(col + HALGAIN * hal_blur(HalH, tc, float2(0.0, 1.0 / out_size().y)), 1.0);

    if (MIXAMT < 1.0)
    {
        float2 face = tube_curve(tc);
        float2 p = flyback_warp(face);
        col = lerp(to_linear(original(p)) * inside(p) * tube_edge(face), col, MIXAMT);
    }
    // glow and halation come after the curve: keep them inside the glass
    col *= tube_edge(tube_curve(tc));
    return float4(to_srgb(col), 1.0);
}
