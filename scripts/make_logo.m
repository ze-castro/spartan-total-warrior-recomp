/* Draws assets/logo.png: the project's own wordmark, in the spirit of the game's key art (embossed gold capitals, a cold blue light streak
 * between the lines, a row of shield teeth) but built from system fonts and vector shapes, so it contains no game artwork.
 *
 *   clang -fobjc-arc -framework Cocoa -framework CoreText -o /tmp/make_logo scripts/make_logo.m
 *   /tmp/make_logo assets/logo.png [Font-Name, default Palatino-Bold] [none|dark|light]
 */
#import <Cocoa/Cocoa.h>
#import <CoreText/CoreText.h>

static const int W = 1800, H = 600;

static unsigned rng_state = 12345;
static float frand(void) { rng_state = rng_state * 1664525u + 1013904223u; return (rng_state >> 8) / 16777216.0f; }

static CGPathRef text_path(NSString *s, NSString *fontName, CGFloat size, CGFloat targetWidth, CGFloat kernEm, CGPoint centre, CGRect *bounds) {
    CGFloat sz = size;
    for (int pass = 0; pass < 2; pass++) {                        /* second pass rescales the font so the line is exactly targetWidth wide */
        CTFontRef font = CTFontCreateWithName((__bridge CFStringRef)fontName, sz, NULL);
        NSDictionary *attrs = @{ (id)kCTFontAttributeName: (__bridge id)font, (id)kCTKernAttributeName: @(sz * kernEm) };
        CTLineRef line = CTLineCreateWithAttributedString((__bridge CFAttributedStringRef)[[NSAttributedString alloc] initWithString:s attributes:attrs]);
        CGRect b = CTLineGetImageBounds(line, NULL);
        if (pass == 0) { sz = sz * targetWidth / b.size.width; CFRelease(line); CFRelease(font); continue; }
        CGMutablePathRef path = CGPathCreateMutable();
        CGFloat ox = centre.x - b.size.width / 2 - b.origin.x, oy = centre.y - b.size.height / 2 - b.origin.y;
        CFArrayRef runs = CTLineGetGlyphRuns(line);
        for (CFIndex r = 0; r < CFArrayGetCount(runs); r++) {
            CTRunRef run = CFArrayGetValueAtIndex(runs, r);
            CTFontRef rf = CFDictionaryGetValue(CTRunGetAttributes(run), kCTFontAttributeName);
            CFIndex n = CTRunGetGlyphCount(run);
            CGGlyph g[n]; CGPoint pos[n];
            CTRunGetGlyphs(run, CFRangeMake(0, n), g); CTRunGetPositions(run, CFRangeMake(0, n), pos);
            for (CFIndex i = 0; i < n; i++) {
                CGPathRef gp = CTFontCreatePathForGlyph(rf, g[i], NULL);
                if (gp) { CGAffineTransform t = CGAffineTransformMakeTranslation(ox + pos[i].x, oy + pos[i].y); CGPathAddPath(path, &t, gp); CGPathRelease(gp); }
            }
        }
        if (bounds) *bounds = CGRectMake(centre.x - b.size.width / 2, centre.y - b.size.height / 2, b.size.width, b.size.height);
        CFRelease(line); CFRelease(font);
        return path;
    }
    return NULL;
}

static CGGradientRef gradient(NSArray<NSColor *> *cols, const CGFloat *locs) {
    CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    NSMutableArray *cg = [NSMutableArray array];
    for (NSColor *c in cols) [cg addObject:(__bridge id)[c CGColor]];
    CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)cg, locs);
    CGColorSpaceRelease(cs);
    return g;
}
#define RGBA(r, g, b, a) [NSColor colorWithSRGBRed:(r) / 255.0 green:(g) / 255.0 blue:(b) / 255.0 alpha:(a)]

/* embossed gold: dark outline and drop shadow, a metal gradient, a lit bevel on the upper-left edges, a shaded one on the lower-right, fine grain */
static void gold(CGContextRef c, CGPathRef path, CGRect b, CGFloat bevel) {
    CGContextSaveGState(c);                                                                        /* outline + shadow */
    CGContextSetShadowWithColor(c, CGSizeMake(0, -bevel * 1.6), bevel * 3.5, [RGBA(0, 0, 0, 0.85) CGColor]);
    CGContextAddPath(c, path); CGContextSetLineWidth(c, bevel * 1.7); CGContextSetLineJoin(c, kCGLineJoinMiter);
    CGContextSetStrokeColorWithColor(c, [RGBA(38, 22, 8, 1) CGColor]); CGContextStrokePath(c);
    CGContextRestoreGState(c);

    CGContextSaveGState(c);
    CGContextAddPath(c, path); CGContextClip(c);
    CGFloat locs[] = { 0.0, 0.30, 0.52, 0.53, 0.78, 1.0 };                                           /* a bright top, a darker lower half with a crisp "horizon" */
    CGGradientRef g = gradient(@[RGBA(255, 240, 196, 1), RGBA(236, 202, 130, 1), RGBA(196, 146, 66, 1), RGBA(168, 118, 48, 1), RGBA(128, 84, 30, 1), RGBA(98, 62, 22, 1)], locs);
    CGContextDrawLinearGradient(c, g, CGPointMake(0, CGRectGetMaxY(b)), CGPointMake(0, CGRectGetMinY(b)), 0);
    CGGradientRelease(g);
    CGFloat dl[] = { 0.0, 0.5, 1.0 };                                                                /* a soft diagonal sheen */
    g = gradient(@[RGBA(255, 255, 255, 0.0), RGBA(255, 250, 225, 0.22), RGBA(255, 255, 255, 0.0)], dl);
    CGContextDrawLinearGradient(c, g, CGPointMake(CGRectGetMinX(b) + b.size.width * 0.15, CGRectGetMaxY(b)), CGPointMake(CGRectGetMinX(b) + b.size.width * 0.55, CGRectGetMinY(b)), 0);
    CGGradientRelease(g);
    for (int pass = 0; pass < 2; pass++) {                                                           /* bevel: an offset stroke, visible only inside the letter */
        CGContextSaveGState(c);
        CGContextTranslateCTM(c, pass == 0 ? bevel : -bevel, pass == 0 ? -bevel : bevel);
        CGContextAddPath(c, path);
        CGContextSetLineWidth(c, bevel * 1.7);
        CGContextSetStrokeColorWithColor(c, pass == 0 ? [RGBA(255, 248, 214, 0.95) CGColor] : [RGBA(60, 34, 10, 0.75) CGColor]);
        CGContextStrokePath(c);
        CGContextRestoreGState(c);
    }
    for (int i = 0; i < 14000; i++) {                                                                /* grain */
        CGFloat x = CGRectGetMinX(b) + frand() * b.size.width, y = CGRectGetMinY(b) + frand() * b.size.height;
        CGContextSetFillColorWithColor(c, frand() > 0.5 ? [RGBA(255, 244, 210, 0.08) CGColor] : [RGBA(40, 20, 4, 0.09) CGColor]);
        CGContextFillRect(c, CGRectMake(x, y, 1.6, 1.6));
    }
    CGContextRestoreGState(c);
}

static void streak(CGContextRef c, CGFloat cx, CGFloat cy, CGFloat len) {                           /* the cold light line */
    CGContextSaveGState(c);
    CGContextTranslateCTM(c, cx, cy); CGContextScaleCTM(c, 1, 0.045);
    CGFloat locs[] = { 0.0, 0.18, 0.55, 1.0 };
    CGGradientRef g = gradient(@[RGBA(230, 244, 255, 0.95), RGBA(110, 170, 255, 0.55), RGBA(50, 100, 240, 0.18), RGBA(30, 70, 220, 0.0)], locs);
    CGContextDrawRadialGradient(c, g, CGPointZero, 0, CGPointZero, len / 2, 0);
    CGGradientRelease(g);
    CGContextRestoreGState(c);
    CGFloat ll[] = { 0.0, 0.5, 1.0 };
    CGGradientRef core = gradient(@[RGBA(180, 215, 255, 0.0), RGBA(255, 255, 255, 1.0), RGBA(180, 215, 255, 0.0)], ll);
    CGContextSaveGState(c);
    CGContextClipToRect(c, CGRectMake(cx - len * 0.42, cy - 1.5, len * 0.84, 3));
    CGContextDrawLinearGradient(c, core, CGPointMake(cx - len * 0.42, cy), CGPointMake(cx + len * 0.42, cy), 0);
    CGContextRestoreGState(c);
    CGGradientRelease(core);
}

static CGPathRef teeth(CGFloat x0, CGFloat x1, CGFloat y, CGFloat h, CGFloat pitch, BOOL up) {   /* a row of shield-edge triangles */
    CGMutablePathRef p = CGPathCreateMutable();
    for (CGFloat x = x0; x + pitch <= x1 + 0.1; x += pitch) {
        CGPathMoveToPoint(p, NULL, x, y); CGPathAddLineToPoint(p, NULL, x + pitch / 2, y + (up ? h : -h)); CGPathAddLineToPoint(p, NULL, x + pitch, y); CGPathCloseSubpath(p);
    }
    return p;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 2) { fprintf(stderr, "usage: make_logo out.png [font] [none|dark|light]  (dark / light only to preview the logo on a background)\n"); return 1; }
        NSString *font = argc > 2 ? @(argv[2]) : @"Palatino-Bold";
        BOOL dark = argc > 3 && !strcmp(argv[3], "dark"), light = argc > 3 && !strcmp(argv[3], "light");
        NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:16 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
                                                                    colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:64];
        NSGraphicsContext *gc = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
        [NSGraphicsContext setCurrentContext:gc];
        CGContextRef c = gc.CGContext;
        if (dark) { CGContextSetFillColorWithColor(c, [RGBA(8, 12, 26, 1) CGColor]); CGContextFillRect(c, CGRectMake(0, 0, W, H)); }

        if (light) { CGContextSetFillColorWithColor(c, [RGBA(255, 255, 255, 1) CGColor]); CGContextFillRect(c, CGRectMake(0, 0, W, H)); }

        CGRect b1, b2, b3;
        CGPathRef spartan = text_path(@"SPARTAN", font, 300, 1480, 0.075, CGPointMake(W / 2, 436), &b1);
        CGPathRef total = text_path(@"TOTAL WARRIOR", font, 160, 1230, 0.085, CGPointMake(W / 2, 252), &b2);
        CGPathRef recomp = text_path(@"RECOMP", font, 70, 330, 0.30, CGPointMake(W / 2, 98), &b3);

        streak(c, W / 2, 358, 1640);                                  /* behind the lower line, like the light bar in the key art */
        gold(c, spartan, b1, 4.5);
        gold(c, total, b2, 3.4);
        gold(c, recomp, b3, 2.4);

        CGFloat gap = 46, tx0 = W / 2 - 615, tx1 = W / 2 + 615;       /* shield teeth either side of RECOMP, with a lambda mark at each end */
        CGPathRef tl = teeth(tx0, CGRectGetMinX(b3) - gap, 82, 26, 26, YES), tr = teeth(CGRectGetMaxX(b3) + gap, tx1, 82, 26, 26, YES);
        CGRect tb = CGRectMake(tx0, 60, tx1 - tx0, 50);
        gold(c, tl, tb, 1.6); gold(c, tr, tb, 1.6);
        CGPathRelease(tl); CGPathRelease(tr);
        CGPathRelease(spartan); CGPathRelease(total); CGPathRelease(recomp);

        NSData *png = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        [png writeToFile:@(argv[1]) atomically:YES];
    }
    return 0;
}
