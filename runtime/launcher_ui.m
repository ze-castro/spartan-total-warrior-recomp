#import "launcher_ui.h"

/* ---- palette and fonts ---- */
#define RGB(r, g, b, a) [NSColor colorWithSRGBRed:(r) / 255.0 green:(g) / 255.0 blue:(b) / 255.0 alpha:(a)]
NSColor *stw_gold(void)    { return RGB(214, 196, 150, 1); }
NSColor *stw_gold_hi(void) { return RGB(248, 244, 232, 1); }
NSColor *stw_edge(CGFloat a) { return RGB(132, 176, 246, a); }
NSColor *stw_text(void)    { return RGB(234, 236, 232, 1); }
NSColor *stw_muted(void)   { return RGB(142, 160, 198, 1); }
NSColor *stw_ok(void)      { return RGB(142, 208, 150, 1); }
NSColor *stw_bad(void)     { return RGB(244, 128, 104, 1); }

NSFont *stw_heading(CGFloat size) {
    for (NSString *n in @[@"Optima-Bold", @"Optima-ExtraBlack", @"Palatino-Bold"]) {
        NSFont *f = [NSFont fontWithName:n size:size];
        if (f) return f;
    }
    return [NSFont boldSystemFontOfSize:size];
}
NSFont *stw_body(CGFloat size, BOOL bold) { return bold ? [NSFont systemFontOfSize:size weight:NSFontWeightSemibold] : [NSFont systemFontOfSize:size]; }

NSAttributedString *stw_caps(NSString *text, NSFont *font, NSColor *color, CGFloat kern) {
    return [[NSAttributedString alloc] initWithString:text attributes:@{ NSFontAttributeName: font, NSForegroundColorAttributeName: color, NSKernAttributeName: @(kern) }];
}

NSTextField *stw_label(NSString *text, NSRect frame, StwLabelStyle style, NSView *parent) {
    NSTextField *l = [NSTextField labelWithString:text];
    l.frame = frame;
    switch (style) {
    case StwLabelBody:    l.font = stw_body(13, NO);  l.textColor = stw_text(); break;
    case StwLabelField:   l.font = stw_body(13, YES); l.textColor = stw_text(); break;
    case StwLabelNote:    l.font = stw_body(11, NO);  l.textColor = stw_muted();
        l.lineBreakMode = NSLineBreakByWordWrapping; l.maximumNumberOfLines = 3; l.preferredMaxLayoutWidth = frame.size.width; break;
    case StwLabelSection: l.attributedStringValue = stw_caps(text.uppercaseString, stw_heading(11), stw_gold(), 1.8); break;
    case StwLabelTitle:   l.attributedStringValue = stw_caps(text.uppercaseString, stw_heading(15), stw_gold_hi(), 1.8); break;
    }
    if (parent) [parent addSubview:l];
    return l;
}

/* ---- generated clouds: domain-warped value noise in deep blues with a cold glow on the right ---- */
static float hash2(int x, int y) {
    unsigned h = (unsigned)x * 374761393u + (unsigned)y * 668265263u;
    h = (h ^ (h >> 13)) * 1274126177u;
    return (float)((h ^ (h >> 16)) & 0xffff) / 65535.0f;
}
static float vnoise(float x, float y) {
    int xi = (int)floorf(x), yi = (int)floorf(y);
    float xf = x - xi, yf = y - yi, u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf);
    float a = hash2(xi, yi), b = hash2(xi + 1, yi), c = hash2(xi, yi + 1), d = hash2(xi + 1, yi + 1);
    float top = a + (b - a) * u, bot = c + (d - c) * u;
    return top + (bot - top) * v;
}
static float fbm(float x, float y) {
    float s = 0, a = 0.5f;
    for (int i = 0; i < 5; i++) { s += a * vnoise(x, y); x = x * 2.03f + 7.1f; y = y * 2.03f + 3.7f; a *= 0.5f; }
    return s;
}
static float smooth(float lo, float hi, float x) { float t = fminf(1, fmaxf(0, (x - lo) / (hi - lo))); return t * t * (3 - 2 * t); }

static NSImage *clouds_image(NSSize size) {
    static NSImage *cached; static NSSize cachedSize;
    if (cached && NSEqualSizes(cachedSize, size)) return cached;
    int w = (int)(size.width / 2), h = (int)(size.height / 2);                 /* smooth clouds: half resolution, stretched */
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:w pixelsHigh:h bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
                                                                colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:w * 4 bitsPerPixel:32];
    unsigned char *px = rep.bitmapData;
    float aspect = (float)w / h;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        float u = (float)x / w, v = (float)y / h;                                /* v: 0 = top */
        float fx = u * aspect * 2.6f, fy = v * 2.6f;
        float qx = fbm(fx, fy), qy = fbm(fx + 5.2f, fy + 1.3f);
        float n = fbm(fx + 2.6f * qx, fy + 2.6f * qy);
        float t = smooth(0.30f, 0.80f, n), t2 = smooth(0.58f, 0.92f, n);
        float r = 3 + (16 - 3) * t, g = 8 + (34 - 8) * t, b = 24 + (92 - 24) * t;            /* deep navy to slate blue */
        r += 30 * t2; g += 62 * t2; b += 110 * t2;                                              /* paler wisps in the thickest cloud */
        float dx = (u - 0.90f) * aspect, dy = (v - 0.50f) * 1.05f, d2 = dx * dx + dy * dy;      /* the cold glow, right of centre */
        float gl = expf(-d2 / 0.050f) * (0.55f + 0.45f * n);
        r += 70 * gl; g += 150 * gl; b += 235 * gl;
        float vx = (u - 0.5f) * 1.6f, vy = (v - 0.5f) * 1.2f, vig = 1.0f - 0.55f * fminf(1, vx * vx + vy * vy);   /* darker towards the corners */
        r *= vig; g *= vig; b *= vig;
        unsigned char *o = px + ((h - 1 - y) * w + x) * 4;                                        /* bitmap rows run bottom-up for the image */
        o[0] = (unsigned char)fminf(255, r); o[1] = (unsigned char)fminf(255, g); o[2] = (unsigned char)fminf(255, b); o[3] = 255;
    }
    cached = [[NSImage alloc] initWithSize:NSMakeSize(w, h)];
    [cached addRepresentation:rep];
    cachedSize = size;
    return cached;
}

/* ---- rune bands: rows of carved glyphs between two pale lines, like the game's menu frame ---- */
static void draw_rune(CGFloat x, CGFloat y, CGFloat h, unsigned seed) {
    CGFloat w = h * 0.56, m = w / 2;
    NSBezierPath *p = [NSBezierPath bezierPath];
    p.lineWidth = 1.7; p.lineCapStyle = NSLineCapStyleRound; p.lineJoinStyle = NSLineJoinStyleRound;
#define MV(px, py) [p moveToPoint:NSMakePoint(x + (px), y + (py))]
#define LN(px, py) [p lineToPoint:NSMakePoint(x + (px), y + (py))]
    switch (seed % 14) {
    case 0:  MV(m, 0); LN(m, h); MV(0, h); LN(w, h); break;                                       /* T */
    case 1:  MV(0, 0); LN(m, h); LN(w, 0); break;                                                /* lambda */
    case 2:  [p appendBezierPathWithOvalInRect:NSMakeRect(x + 1, y + h * 0.18, w - 2, h * 0.64)]; break;
    case 3:  MV(0, h); LN(w, h * 0.66); LN(0, h * 0.33); LN(w, 0); break;                         /* zig-zag */
    case 4:  MV(m, 0); LN(w, h / 2); LN(m, h); LN(0, h / 2); LN(m, 0); break;                      /* diamond */
    case 5:  MV(m, 0); LN(m, h); MV(0, h * 0.8); LN(m, h * 0.55); LN(w, h * 0.8); break;           /* stem with a roof */
    case 6:  MV(0, 0); LN(0, h); MV(w, 0); LN(w, h); MV(0, h / 2); LN(w, h / 2); break;             /* H */
    case 7:  MV(0, 0); LN(w, h); MV(0, h); LN(w, 0); break;                                       /* X */
    case 8:  MV(w, h); LN(0, h); LN(0, 0); LN(w, 0); MV(0, h / 2); LN(w * 0.8, h / 2); break;       /* E */
    case 9:  MV(0, h * 0.2); LN(m, 0); LN(w, h * 0.2); LN(w, h); LN(0, h); LN(0, h * 0.2); break;   /* shield */
    case 10: MV(0, 0); LN(0, h); LN(w, h * 0.7); LN(0, h * 0.4); break;                           /* P-like */
    case 11: MV(m, 0); LN(m, h); MV(0, h * 0.3); LN(m, h * 0.55); LN(w, h * 0.3); break;           /* branch */
    case 12: MV(0, h); LN(w, h); LN(0, 0); LN(w, 0); break;                                       /* Z */
    default: MV(0, 0); LN(m, h * 0.55); LN(w, 0); MV(m, h * 0.55); LN(m, h); break;                /* psi-like */
    }
    if (seed & 0x10) { MV(m - 1, h + 3); LN(m + 1, h + 3); }                                    /* a tick above some of them */
    [p stroke];
#undef MV
#undef LN
}
static void draw_band(NSRect r, BOOL top, unsigned seed) {
    [[[NSGradient alloc] initWithStartingColor:RGB(2, 6, 22, 0.96) endingColor:RGB(10, 22, 58, 0.96)] drawInRect:r angle:top ? -90 : 90];
    /* the band's two lines: a bright one on the inner edge, a faint one next to it */
    CGFloat edgeY = top ? r.origin.y : NSMaxY(r) - 1, dir = top ? 1 : -1;
    [stw_edge(0.80) setFill]; NSRectFillUsingOperation(NSMakeRect(r.origin.x, edgeY, r.size.width, 1), NSCompositingOperationSourceOver);
    [stw_edge(0.28) setFill]; NSRectFillUsingOperation(NSMakeRect(r.origin.x, edgeY + dir * 4, r.size.width, 1), NSCompositingOperationSourceOver);
    CGFloat gh = 15, pitch = 25, y = NSMidY(r) - gh / 2 + (top ? -1 : 1);
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(r);
    NSShadow *sh = [NSShadow new]; sh.shadowColor = RGB(70, 130, 255, 0.55); sh.shadowBlurRadius = 4; sh.shadowOffset = NSZeroSize;
    [sh set];
    for (CGFloat x = r.origin.x + 12; x < NSMaxX(r) - 12; x += pitch) {
        seed = seed * 1664525u + 1013904223u;
        [RGB(58, 100, 196, 0.95) setStroke];
        draw_rune(x, y, gh, seed >> 12);
    }
    [NSGraphicsContext restoreGraphicsState];
}

/* ---- backdrop, card ---- */
@implementation StwBackdrop
- (BOOL)mouseDownCanMoveWindow { return YES; }
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    NSRect b = self.bounds;
    [clouds_image(b.size) drawInRect:b fromRect:NSZeroRect operation:NSCompositingOperationCopy fraction:1.0 respectFlipped:YES hints:@{ NSImageHintInterpolation: @(NSImageInterpolationHigh) }];
    draw_band(NSMakeRect(0, b.size.height - STW_BAND_TOP, b.size.width, STW_BAND_TOP), YES, 7);
    draw_band(NSMakeRect(0, 0, b.size.width, STW_BAND_BOTTOM), NO, 31);
}
@end

@implementation StwCard
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    NSBezierPath *p = [NSBezierPath bezierPathWithRoundedRect:NSInsetRect(self.bounds, 0.5, 0.5) xRadius:4 yRadius:4];
    if (self.solid) { [RGB(6, 12, 32, 1) setFill]; [p fill]; }
    [RGB(2, 8, 28, 0.58) setFill]; [p fill];
    [stw_edge(0.36) setStroke]; p.lineWidth = 1; [p stroke];
}
@end

@implementation StwStripes
- (void)drawRect:(NSRect)dirty {
    CGFloat h = self.rowHeight > 0 ? self.rowHeight : 30;
    NSRect b = self.bounds;
    [RGB(150, 190, 255, 0.045) setFill];
    for (int i = 0; ; i++) {
        CGFloat top = b.size.height - i * h;
        if (top <= 0) break;
        if (i & 1) { NSRect r = NSMakeRect(0, top - h, b.size.width, h); if (NSIntersectsRect(r, dirty)) NSRectFillUsingOperation(r, NSCompositingOperationSourceOver); }
    }
}
@end

/* ---- materials: matte bronze, dark iron, carved sockets. Everything has grain and a bevel; nothing glows or has a glossy sheen. ---- */
static NSColor *grain_color(void) {
    static NSColor *c;
    if (c) return c;
    int n = 96;
    NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:n pixelsHigh:n bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
                                                                colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:n * 4 bitsPerPixel:32];
    unsigned char *px = rep.bitmapData;
    unsigned s = 987654321u;
    for (int i = 0; i < n * n; i++) {
        s = s * 1664525u + 1013904223u;
        int v = (s >> 16) & 0xff;
        px[i * 4 + 0] = px[i * 4 + 1] = px[i * 4 + 2] = v > 127 ? 255 : 0;
        px[i * 4 + 3] = (unsigned char)(v > 127 ? (v - 127) / 7 : (127 - v) / 5);     /* light and dark specks of different strength */
    }
    NSImage *img = [[NSImage alloc] initWithSize:NSMakeSize(n, n)];
    [img addRepresentation:rep];
    c = [NSColor colorWithPatternImage:img];
    return c;
}
static void fill_grain(NSBezierPath *p, CGFloat amount) {
    [NSGraphicsContext saveGraphicsState];
    [p addClip];
    CGContextSetAlpha(NSGraphicsContext.currentContext.CGContext, amount);
    [grain_color() setFill]; NSRectFillUsingOperation(p.bounds, NSCompositingOperationSourceOver);
    [NSGraphicsContext restoreGraphicsState];
}
/* a bevelled plate: body gradient, grain, a lit edge on one side and a shaded one on the other (swapped when pressed) */
static void plate(NSRect r, CGFloat rad, NSColor *top, NSColor *bot, BOOL pressed, CGFloat grain) {
    NSBezierPath *outline = [NSBezierPath bezierPathWithRoundedRect:r xRadius:rad yRadius:rad];
    [RGB(0, 0, 0, 0.9) setFill]; [outline fill];
    NSRect b = NSInsetRect(r, 1, 1);
    NSBezierPath *body = [NSBezierPath bezierPathWithRoundedRect:b xRadius:rad - 1 yRadius:rad - 1];
    [[[NSGradient alloc] initWithStartingColor:pressed ? bot : top endingColor:pressed ? top : bot] drawInBezierPath:body angle:-90];
    fill_grain(body, 1.0 * grain);
    [NSGraphicsContext saveGraphicsState];
    [body addClip];
    NSColor *lit = RGB(255, 236, 190, 0.60), *shade = RGB(0, 0, 0, 0.55);
    [pressed ? shade : lit setFill];                                                                           /* top and left edges */
    NSRectFillUsingOperation(NSMakeRect(b.origin.x, NSMaxY(b) - 1.5, b.size.width, 1.5), NSCompositingOperationSourceOver);
    NSRectFillUsingOperation(NSMakeRect(b.origin.x, b.origin.y, 1.2, b.size.height), NSCompositingOperationSourceOver);
    [pressed ? lit : shade setFill];                                                                           /* bottom and right edges */
    NSRectFillUsingOperation(NSMakeRect(b.origin.x, b.origin.y, b.size.width, 2.5), NSCompositingOperationSourceOver);
    NSRectFillUsingOperation(NSMakeRect(NSMaxX(b) - 2, b.origin.y, 2, b.size.height), NSCompositingOperationSourceOver);
    [NSGraphicsContext restoreGraphicsState];
}
/* a carved socket (the opposite of a plate): dark, with the shadow on the top-left inside and a light lip on the bottom-right */
static void carved(NSRect r, CGFloat rad, CGFloat alpha) {
    NSBezierPath *p = [NSBezierPath bezierPathWithRoundedRect:r xRadius:rad yRadius:rad];
    [[[NSGradient alloc] initWithStartingColor:RGB(2, 6, 18, alpha) endingColor:RGB(10, 16, 34, alpha)] drawInBezierPath:p angle:-90];
    fill_grain(p, 0.7);
    [NSGraphicsContext saveGraphicsState];
    [p addClip];
    [RGB(0, 0, 0, 0.75) setFill];
    NSRectFillUsingOperation(NSMakeRect(r.origin.x, NSMaxY(r) - 2, r.size.width, 2), NSCompositingOperationSourceOver);
    NSRectFillUsingOperation(NSMakeRect(r.origin.x, r.origin.y, 1.5, r.size.height), NSCompositingOperationSourceOver);
    [NSGraphicsContext restoreGraphicsState];
    [RGB(214, 196, 150, 0.32) setStroke];                                                                    /* the lip catching light */
    NSBezierPath *lip = [NSBezierPath bezierPath]; lip.lineWidth = 1;
    [lip moveToPoint:NSMakePoint(r.origin.x + rad, r.origin.y + 0.5)]; [lip lineToPoint:NSMakePoint(NSMaxX(r) - rad, r.origin.y + 0.5)]; [lip stroke];
}
static void rivet(NSPoint c, CGFloat d, NSColor *base) {
    NSRect rr = NSMakeRect(c.x - d / 2, c.y - d / 2, d, d);
    [RGB(0, 0, 0, 0.55) setFill]; [[NSBezierPath bezierPathWithOvalInRect:NSOffsetRect(rr, 0.4, -0.9)] fill];
    NSBezierPath *o = [NSBezierPath bezierPathWithOvalInRect:rr];
    [[[NSGradient alloc] initWithStartingColor:RGB(255, 236, 190, 1) endingColor:base] drawInBezierPath:o angle:-60];
}
static void engraved(NSString *title, NSFont *font, NSColor *ink, NSColor *lip, CGFloat kern, NSRect r, CGFloat dy) {   /* text cut into the surface: a light lip underneath */
    NSAttributedString *light = stw_caps(title, font, lip, kern), *dark = stw_caps(title, font, ink, kern);
    NSSize sz = dark.size;
    NSPoint o = NSMakePoint(NSMidX(r) - sz.width / 2, NSMidY(r) - sz.height / 2 + dy);
    [light drawAtPoint:NSMakePoint(o.x, o.y - 1)];
    [dark drawAtPoint:o];
}

/* ---- buttons ---- */
static void draw_centered(NSAttributedString *s, NSRect r) {
    NSSize sz = s.size;
    [s drawAtPoint:NSMakePoint(NSMidX(r) - sz.width / 2, NSMidY(r) - sz.height / 2)];
}

@interface StwButton () { BOOL _hover, _down; }
@end
@implementation StwButton
- (BOOL)isFlipped { return NO; }                          /* NSButton is flipped by default; the drawing code below assumes the origin at the bottom */
+ (instancetype)stwTitle:(NSString *)title primary:(BOOL)primary target:(id)target action:(SEL)action {
    StwButton *b = [[StwButton alloc] initWithFrame:NSMakeRect(0, 0, 100, 30)];
    b.title = title; b.primary = primary; b.target = target; b.action = action;
    b.bordered = NO; b.buttonType = NSButtonTypeMomentaryPushIn;
    return b;
}
- (BOOL)isOpaque { return NO; }
- (void)updateTrackingAreas {
    for (NSTrackingArea *t in self.trackingAreas) [self removeTrackingArea:t];
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds options:NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways owner:self userInfo:nil]];
    [super updateTrackingAreas];
}
- (void)mouseEntered:(NSEvent *)e { (void)e; _hover = YES; self.needsDisplay = YES; }
- (void)mouseExited:(NSEvent *)e { (void)e; _hover = NO; self.needsDisplay = YES; }
- (void)mouseDown:(NSEvent *)e {
    if (!self.isEnabled) return;
    _down = YES; self.needsDisplay = YES;
    [super mouseDown:e];                                  /* tracks until the button is released, then sends the action */
    _down = NO; self.needsDisplay = YES;
}
- (void)setEnabled:(BOOL)on { [super setEnabled:on]; self.needsDisplay = YES; }
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    BOOL en = self.isEnabled;
    NSRect r = NSInsetRect(self.bounds, 1, 2);
    CGFloat dy = _down ? -1 : 0;
    if (self.primary) {                                   /* a bronze plate with four rivets, the lettering cut into it */
        NSColor *top = _hover ? RGB(206, 156, 78, 1) : RGB(186, 138, 66, 1), *bot = _hover ? RGB(122, 80, 32, 1) : RGB(104, 66, 26, 1);
        if (!en) { top = RGB(86, 84, 82, 1); bot = RGB(52, 50, 50, 1); }
        if (!_down) { [RGB(0, 0, 0, 0.5) setFill]; [[NSBezierPath bezierPathWithRoundedRect:NSOffsetRect(r, 0, -2) xRadius:7 yRadius:7] fill]; }           /* it stands off the page */
        plate(_down ? NSOffsetRect(r, 0, -1) : r, 7, top, bot, _down, 1.0);
        NSColor *rv = en ? RGB(150, 104, 44, 1) : RGB(90, 88, 86, 1);
        CGFloat ix = 11; NSRect rr = _down ? NSOffsetRect(r, 0, -1) : r;
        rivet(NSMakePoint(NSMinX(rr) + ix, NSMaxY(rr) - ix), 5, rv); rivet(NSMakePoint(NSMaxX(rr) - ix, NSMaxY(rr) - ix), 5, rv);
        rivet(NSMakePoint(NSMinX(rr) + ix, NSMinY(rr) + ix), 5, rv); rivet(NSMakePoint(NSMaxX(rr) - ix, NSMinY(rr) + ix), 5, rv);
        engraved(self.title.uppercaseString, stw_heading(self.font.pointSize > 0 ? self.font.pointSize : 17), en ? RGB(48, 26, 8, 1) : RGB(40, 38, 38, 0.8), en ? RGB(255, 226, 160, 0.55) : RGB(255, 255, 255, 0.12), 3.0, rr, dy);
    } else {                                              /* a dark iron plate with a bronze edge */
        NSColor *top = _hover ? RGB(60, 70, 92, 1) : RGB(46, 54, 74, 1), *bot = _hover ? RGB(30, 36, 52, 1) : RGB(22, 28, 42, 1);
        if (!en) { top = RGB(36, 40, 50, 1); bot = RGB(24, 28, 36, 1); }
        plate(_down ? NSOffsetRect(r, 0, -1) : r, 5, top, bot, _down, 0.9);
        if (en) { [(_hover ? RGB(206, 164, 92, 0.95) : RGB(168, 128, 64, 0.85)) setStroke]; NSBezierPath *e = [NSBezierPath bezierPathWithRoundedRect:NSInsetRect(r, 1.5, 1.5) xRadius:4 yRadius:4]; e.lineWidth = 1; [e stroke]; }
        engraved(self.title.uppercaseString, stw_heading(self.font.pointSize > 0 && self.font.pointSize != 13 ? self.font.pointSize : 11), en ? RGB(226, 210, 170, 1) : RGB(110, 114, 124, 1), RGB(0, 0, 0, 0.7), 1.8, r, dy + 1);
    }
}
@end

@interface StwCheck () { BOOL _hover; }
@end
@implementation StwCheck
- (BOOL)isFlipped { return NO; }
+ (instancetype)stwTitle:(NSString *)title target:(id)target action:(SEL)action {
    StwCheck *b = [[StwCheck alloc] initWithFrame:NSMakeRect(0, 0, 400, 22)];
    b.buttonType = NSButtonTypeSwitch; b.title = title; b.target = target; b.action = action; b.bordered = NO;
    return b;
}
- (void)updateTrackingAreas {
    for (NSTrackingArea *t in self.trackingAreas) [self removeTrackingArea:t];
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds options:NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways owner:self userInfo:nil]];
    [super updateTrackingAreas];
}
- (void)mouseEntered:(NSEvent *)e { (void)e; _hover = YES; self.needsDisplay = YES; }
- (void)mouseExited:(NSEvent *)e { (void)e; _hover = NO; self.needsDisplay = YES; }
- (void)mouseDown:(NSEvent *)e { [super mouseDown:e]; self.needsDisplay = YES; }
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    CGFloat s = 19, y = floor((self.bounds.size.height - s) / 2);
    NSRect box = NSMakeRect(1, y, s, s);
    [RGB(168, 128, 64, _hover ? 1.0 : 0.8) setFill];                                                            /* a bronze frame around a carved socket */
    [[NSBezierPath bezierPathWithRoundedRect:NSInsetRect(box, -1, -1) xRadius:5 yRadius:5] fill];
    carved(NSInsetRect(box, 1.5, 1.5), 3, 1.0);
    if (self.state == NSControlStateValueOn) {                                                                  /* a gold check inlaid in it */
        NSBezierPath *c = [NSBezierPath bezierPath];
        CGFloat x0 = box.origin.x;
        [c moveToPoint:NSMakePoint(x0 + 4.5, y + 9.5)]; [c lineToPoint:NSMakePoint(x0 + 8, y + 5.5)]; [c lineToPoint:NSMakePoint(x0 + 14.5, y + 13.5)];
        c.lineCapStyle = NSLineCapStyleRound; c.lineJoinStyle = NSLineJoinStyleRound;
        c.lineWidth = 3.6; [RGB(0, 0, 0, 0.7) setStroke]; NSAffineTransform *t = [NSAffineTransform transform]; [t translateXBy:0.4 yBy:-1]; [[t transformBezierPath:c] stroke];
        c.lineWidth = 2.6; [RGB(226, 184, 104, 1) setStroke]; [c stroke];
    }
    NSAttributedString *t = [[NSAttributedString alloc] initWithString:self.title attributes:@{ NSFontAttributeName: stw_body(13, NO), NSForegroundColorAttributeName: stw_text() }];
    [t drawAtPoint:NSMakePoint(s + 12, floor((self.bounds.size.height - t.size.height) / 2))];
}
@end

/* ---- slider: a carved groove with a bronze inlay and a bronze disc ---- */
@interface StwSliderCell : NSSliderCell @end
@implementation StwSliderCell
- (void)drawBarInside:(NSRect)rect flipped:(BOOL)flipped {
    (void)flipped;
    CGFloat h = 7, y = floor(NSMidY(rect) - h / 2);
    NSRect track = NSMakeRect(rect.origin.x, y, rect.size.width, h);
    carved(track, h / 2, 1.0);
    double span = self.maxValue - self.minValue, t = span > 0 ? (self.doubleValue - self.minValue) / span : 0;
    NSRect fill = NSInsetRect(NSMakeRect(track.origin.x, y, MAX(h, track.size.width * t), h), 1.5, 1.5);
    NSBezierPath *fp = [NSBezierPath bezierPathWithRoundedRect:fill xRadius:fill.size.height / 2 yRadius:fill.size.height / 2];
    [[[NSGradient alloc] initWithStartingColor:RGB(224, 180, 100, 1) endingColor:RGB(150, 104, 44, 1)] drawInBezierPath:fp angle:-90];
    fill_grain(fp, 0.8);
}
- (void)drawKnob:(NSRect)k {
    CGFloat d = 19;
    NSRect c = NSMakeRect(NSMidX(k) - d / 2, NSMidY(k) - d / 2, d, d);
    [RGB(0, 0, 0, 0.55) setFill]; [[NSBezierPath bezierPathWithOvalInRect:NSOffsetRect(c, 0.5, -1.6)] fill];        /* cast shadow */
    [RGB(20, 12, 4, 1) setFill]; [[NSBezierPath bezierPathWithOvalInRect:c] fill];
    NSBezierPath *disc = [NSBezierPath bezierPathWithOvalInRect:NSInsetRect(c, 1.2, 1.2)];
    [[[NSGradient alloc] initWithStartingColor:RGB(236, 196, 118, 1) endingColor:RGB(116, 76, 30, 1)] drawInBezierPath:disc angle:-65];
    fill_grain(disc, 0.9);
    NSBezierPath *dish = [NSBezierPath bezierPathWithOvalInRect:NSInsetRect(c, 5.2, 5.2)];                           /* a dished centre */
    [[[NSGradient alloc] initWithStartingColor:RGB(120, 80, 32, 1) endingColor:RGB(214, 170, 96, 1)] drawInBezierPath:dish angle:-65];
}
@end
@implementation StwSlider
+ (Class)cellClass { return [StwSliderCell class]; }
+ (instancetype)stwValue:(double)v min:(double)lo max:(double)hi target:(id)target action:(SEL)action {
    StwSlider *s = [[StwSlider alloc] initWithFrame:NSMakeRect(0, 0, 200, 24)];
    s.minValue = lo; s.maxValue = hi; s.doubleValue = v; s.target = target; s.action = action;
    return s;
}
@end

/* ---- pop-up: a carved field with a bronze rim ---- */
@interface StwPopup () { BOOL _hover; }
@end
@implementation StwPopup
- (BOOL)isFlipped { return NO; }
- (void)updateTrackingAreas {
    for (NSTrackingArea *t in self.trackingAreas) [self removeTrackingArea:t];
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds options:NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways owner:self userInfo:nil]];
    [super updateTrackingAreas];
}
- (void)mouseEntered:(NSEvent *)e { (void)e; _hover = YES; self.needsDisplay = YES; }
- (void)mouseExited:(NSEvent *)e { (void)e; _hover = NO; self.needsDisplay = YES; }
- (void)mouseDown:(NSEvent *)e { [super mouseDown:e]; self.needsDisplay = YES; }
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    NSRect r = NSInsetRect(self.bounds, 1, 2);
    [RGB(168, 128, 64, _hover && self.isEnabled ? 1.0 : 0.78) setFill];
    [[NSBezierPath bezierPathWithRoundedRect:r xRadius:6 yRadius:6] fill];
    carved(NSInsetRect(r, 1.5, 1.5), 4.5, 1.0);
    NSString *t = self.pullsDown ? self.itemArray.firstObject.title : self.titleOfSelectedItem;
    NSAttributedString *s = [[NSAttributedString alloc] initWithString:t ?: @"" attributes:@{ NSFontAttributeName: stw_body(13, NO), NSForegroundColorAttributeName: self.isEnabled ? stw_text() : stw_muted() }];
    [NSGraphicsContext saveGraphicsState];
    NSRectClip(NSMakeRect(r.origin.x + 10, r.origin.y, r.size.width - 34, r.size.height));
    [s drawAtPoint:NSMakePoint(r.origin.x + 11, NSMidY(r) - s.size.height / 2)];
    [NSGraphicsContext restoreGraphicsState];
    CGFloat cx = NSMaxX(r) - 15, cy = NSMidY(r);                                                   /* a pair of solid bronze arrowheads */
    NSBezierPath *c = [NSBezierPath bezierPath];
    [c moveToPoint:NSMakePoint(cx - 4, cy + 1.5)]; [c lineToPoint:NSMakePoint(cx + 4, cy + 1.5)]; [c lineToPoint:NSMakePoint(cx, cy + 5.5)]; [c closePath];
    [c moveToPoint:NSMakePoint(cx - 4, cy - 1.5)]; [c lineToPoint:NSMakePoint(cx + 4, cy - 1.5)]; [c lineToPoint:NSMakePoint(cx, cy - 5.5)]; [c closePath];
    [RGB(0, 0, 0, 0.6) setFill]; NSAffineTransform *tr = [NSAffineTransform transform]; [tr translateXBy:0 yBy:-1]; [[tr transformBezierPath:c] fill];
    [RGB(214, 172, 100, 1) setFill]; [c fill];
}
@end

/* ---- progress: a groove filled with bronze ---- */
@implementation StwProgress
- (instancetype)initWithFrame:(NSRect)f { if ((self = [super initWithFrame:f])) _maxValue = 100; return self; }
- (void)setDoubleValue:(double)v { _doubleValue = v; self.needsDisplay = YES; }
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    NSRect b = self.bounds;
    CGFloat h = MIN(12.0, b.size.height);
    NSRect tr = NSMakeRect(b.origin.x + 0.5, NSMidY(b) - h / 2, b.size.width - 1, h);
    carved(tr, h / 2, 1.0);
    double span = self.maxValue - self.minValue, t = span > 0 ? MAX(0, MIN(1, (self.doubleValue - self.minValue) / span)) : 0;
    if (t > 0) {
        NSRect fr = NSInsetRect(tr, 2, 2.5);
        fr.size.width = MAX(fr.size.height, fr.size.width * t);
        NSBezierPath *fp = [NSBezierPath bezierPathWithRoundedRect:fr xRadius:fr.size.height / 2 yRadius:fr.size.height / 2];
        [[[NSGradient alloc] initWithStartingColor:RGB(224, 180, 100, 1) endingColor:RGB(146, 100, 42, 1)] drawInBezierPath:fp angle:-90];
        fill_grain(fp, 0.8);
    }
}
@end

/* ---- tab bar: lettering on the dark glass; the open tab gets a bronze bar ---- */
@interface StwTabBar () { NSArray<NSString *> *_titles; NSInteger _hover; }
@end
@implementation StwTabBar
- (instancetype)initWithFrame:(NSRect)f titles:(NSArray<NSString *> *)titles {
    if ((self = [super initWithFrame:f])) { _titles = titles; _hover = -1; }
    return self;
}
- (NSRect)rectForTab:(NSInteger)i { CGFloat w = self.bounds.size.width / _titles.count; return NSMakeRect(i * w, 0, w, self.bounds.size.height); }
- (NSInteger)tabAt:(NSPoint)p { for (NSInteger i = 0; i < (NSInteger)_titles.count; i++) if (NSPointInRect(p, [self rectForTab:i])) return i; return -1; }
- (void)setSelected:(NSInteger)s { _selected = s; self.needsDisplay = YES; }
- (void)updateTrackingAreas {
    for (NSTrackingArea *t in self.trackingAreas) [self removeTrackingArea:t];
    [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:self.bounds options:NSTrackingMouseMoved | NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways owner:self userInfo:nil]];
    [super updateTrackingAreas];
}
- (void)mouseMoved:(NSEvent *)e { NSInteger h = [self tabAt:[self convertPoint:e.locationInWindow fromView:nil]]; if (h != _hover) { _hover = h; self.needsDisplay = YES; } }
- (void)mouseExited:(NSEvent *)e { (void)e; _hover = -1; self.needsDisplay = YES; }
- (void)mouseDown:(NSEvent *)e {
    NSInteger i = [self tabAt:[self convertPoint:e.locationInWindow fromView:nil]];
    if (i >= 0 && i != _selected) { self.selected = i; if (self.onSelect) self.onSelect(i); }
}
- (void)drawRect:(NSRect)dirty {
    (void)dirty;
    NSRect b = self.bounds;
    [stw_edge(0.30) setFill];
    NSRectFillUsingOperation(NSMakeRect(0, 0, b.size.width, 1), NSCompositingOperationSourceOver);
    for (NSInteger i = 0; i < (NSInteger)_titles.count; i++) {
        NSRect r = [self rectForTab:i];
        BOOL sel = i == _selected;
        if (sel) {
            [RGB(0, 4, 20, 0.42) setFill]; NSRectFillUsingOperation(NSMakeRect(r.origin.x, 1, r.size.width, r.size.height - 1), NSCompositingOperationSourceOver);
            NSRect bar = NSMakeRect(r.origin.x + 8, 0, r.size.width - 16, 3);
            NSBezierPath *bp = [NSBezierPath bezierPathWithRect:bar];
            [[[NSGradient alloc] initWithStartingColor:RGB(232, 190, 110, 1) endingColor:RGB(140, 96, 40, 1)] drawInBezierPath:bp angle:-90];
            fill_grain(bp, 0.8);
        } else if (i == _hover) {
            [RGB(255, 235, 200, 0.05) setFill]; NSRectFillUsingOperation(NSMakeRect(r.origin.x, 1, r.size.width, r.size.height - 1), NSCompositingOperationSourceOver);
        }
        NSColor *ink = sel ? RGB(238, 216, 168, 1) : (i == _hover ? stw_text() : stw_muted());
        engraved(_titles[i].uppercaseString, stw_heading(12), ink, RGB(0, 0, 0, 0.0), 2.0, NSMakeRect(r.origin.x, r.origin.y + 3, r.size.width, r.size.height), 0);
    }
}
@end

NSScrollView *stw_scroll(NSRect frame) {
    NSScrollView *sv = [[NSScrollView alloc] initWithFrame:frame];
    sv.hasVerticalScroller = YES; sv.borderType = NSNoBorder; sv.drawsBackground = NO;
    sv.autohidesScrollers = YES; sv.scrollerKnobStyle = NSScrollerKnobStyleLight;
    return sv;
}
