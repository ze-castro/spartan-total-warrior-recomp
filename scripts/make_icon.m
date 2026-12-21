/* Draws the app icon: a bronze shield with a serrated rim and an inlaid Spartan lambda, on a deep blue ground with a cold glow (the launcher's colours).
 *
 *   clang -fobjc-arc -framework Cocoa -o /tmp/make_icon scripts/make_icon.m && /tmp/make_icon out.png [size, default 1024]
 */
#import <Cocoa/Cocoa.h>
#define RGBA(r, g, b, a) [NSColor colorWithSRGBRed:(r) / 255.0 green:(g) / 255.0 blue:(b) / 255.0 alpha:(a)]

static unsigned rs = 777;
static float frand(void) { rs = rs * 1664525u + 1013904223u; return (rs >> 8) / 16777216.0f; }
static CGGradientRef grad(NSArray<NSColor *> *cols, const CGFloat *locs) {
    CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    NSMutableArray *cg = [NSMutableArray array];
    for (NSColor *c in cols) [cg addObject:(__bridge id)c.CGColor];
    CGGradientRef g = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)cg, locs);
    CGColorSpaceRelease(cs);
    return g;
}
static void grain(CGContextRef c, CGRect b, int n, CGFloat px) {
    for (int i = 0; i < n; i++) {
        CGContextSetFillColorWithColor(c, frand() > 0.5 ? RGBA(255, 240, 200, 0.10).CGColor : RGBA(30, 16, 4, 0.12).CGColor);
        CGContextFillRect(c, CGRectMake(b.origin.x + frand() * b.size.width, b.origin.y + frand() * b.size.height, px, px));
    }
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 2) { fprintf(stderr, "usage: make_icon out.png [size]\n"); return 1; }
        int S = argc > 2 ? atoi(argv[2]) : 1024;
        NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:S pixelsHigh:S bitsPerSample:16 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
                                                                    colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:64];
        NSGraphicsContext *gc = [NSGraphicsContext graphicsContextWithBitmapImageRep:rep];
        [NSGraphicsContext setCurrentContext:gc];
        CGContextRef c = gc.CGContext;
        CGFloat u = S / 1024.0, cx = S / 2.0, cy = S / 2.0 - 6 * u;

        /* the macOS icon silhouette: a rounded square with a little margin */
        CGRect sq = CGRectInset(CGRectMake(0, 0, S, S), 40 * u, 40 * u);
        CGPathRef sqp = CGPathCreateWithRoundedRect(sq, 180 * u, 180 * u, NULL);
        CGContextSaveGState(c);
        CGContextSetShadowWithColor(c, CGSizeMake(0, -10 * u), 24 * u, RGBA(0, 0, 0, 0.5).CGColor);
        CGContextAddPath(c, sqp); CGContextSetFillColorWithColor(c, RGBA(8, 14, 34, 1).CGColor); CGContextFillPath(c);
        CGContextRestoreGState(c);
        CGContextSaveGState(c);
        CGContextAddPath(c, sqp); CGContextClip(c);
        CGFloat bl[] = { 0, 1 };
        CGGradientRef g = grad(@[RGBA(18, 36, 86, 1), RGBA(4, 8, 24, 1)], bl);
        CGContextDrawLinearGradient(c, g, CGPointMake(0, S), CGPointMake(0, 0), 0); CGGradientRelease(g);
        CGFloat gl[] = { 0, 0.5, 1 };                                                                  /* the cold glow behind the shield */
        g = grad(@[RGBA(120, 180, 255, 0.55), RGBA(60, 110, 230, 0.22), RGBA(30, 70, 200, 0)], gl);
        CGContextDrawRadialGradient(c, g, CGPointMake(cx, cy + 40 * u), 0, CGPointMake(cx, cy + 40 * u), 470 * u, 0); CGGradientRelease(g);
        CGContextRestoreGState(c);

        /* the shield: serrated rim, bronze face, inner ring */
        CGFloat R = 330 * u, teeth = 36;
        CGMutablePathRef rim = CGPathCreateMutable();
        for (int i = 0; i < teeth * 2; i++) {
            CGFloat a = M_PI * 2 * i / (teeth * 2), r = (i & 1) ? R : R + 46 * u;
            CGPoint p = CGPointMake(cx + cos(a) * r, cy + sin(a) * r);
            if (i == 0) CGPathMoveToPoint(rim, NULL, p.x, p.y); else CGPathAddLineToPoint(rim, NULL, p.x, p.y);
        }
        CGPathCloseSubpath(rim);
        CGContextSaveGState(c);
        CGContextSetShadowWithColor(c, CGSizeMake(0, -14 * u), 30 * u, RGBA(0, 0, 0, 0.8).CGColor);
        CGContextAddPath(c, rim); CGContextSetFillColorWithColor(c, RGBA(70, 44, 16, 1).CGColor); CGContextFillPath(c);
        CGContextRestoreGState(c);
        CGContextSaveGState(c);
        CGContextAddPath(c, rim); CGContextClip(c);
        CGFloat rl[] = { 0, 0.5, 1 };
        g = grad(@[RGBA(120, 82, 34, 1), RGBA(86, 56, 22, 1), RGBA(54, 34, 12, 1)], rl);
        CGContextDrawLinearGradient(c, g, CGPointMake(cx - R, cy + R), CGPointMake(cx + R, cy - R), 0); CGGradientRelease(g);
        CGContextRestoreGState(c);

        CGRect face = CGRectMake(cx - R, cy - R, 2 * R, 2 * R);
        CGContextSaveGState(c);
        CGContextAddEllipseInRect(c, face); CGContextClip(c);
        CGFloat fl[] = { 0, 0.55, 1 };
        g = grad(@[RGBA(252, 224, 150, 1), RGBA(206, 152, 70, 1), RGBA(122, 78, 28, 1)], fl);
        CGContextDrawRadialGradient(c, g, CGPointMake(cx - R * 0.35, cy + R * 0.4), 0, CGPointMake(cx - R * 0.1, cy + R * 0.1), R * 1.35, kCGGradientDrawsAfterEndLocation); CGGradientRelease(g);
        grain(c, face, (int)(60000 * u * u), MAX(1.0, 1.6 * u));
        CGContextRestoreGState(c);
        for (int pass = 0; pass < 2; pass++) {                                                           /* the bevel of the face and a fine inner ring */
            CGContextSaveGState(c);
            CGContextAddEllipseInRect(c, face); CGContextClip(c);
            CGContextTranslateCTM(c, pass == 0 ? 5 * u : -5 * u, pass == 0 ? -5 * u : 5 * u);
            CGContextAddEllipseInRect(c, face); CGContextSetLineWidth(c, 12 * u);
            CGContextSetStrokeColorWithColor(c, pass == 0 ? RGBA(255, 242, 200, 0.85).CGColor : RGBA(50, 28, 8, 0.8).CGColor);
            CGContextStrokePath(c);
            CGContextRestoreGState(c);
        }
        CGContextAddEllipseInRect(c, CGRectInset(face, 34 * u, 34 * u)); CGContextSetLineWidth(c, 5 * u);
        CGContextSetStrokeColorWithColor(c, RGBA(70, 40, 12, 0.85).CGColor); CGContextStrokePath(c);

        /* the lambda, inlaid: a dark cut with a lit lip underneath */
        CGMutablePathRef lam = CGPathCreateMutable();
        CGPathMoveToPoint(lam, NULL, cx - 128 * u, cy - 175 * u); CGPathAddLineToPoint(lam, NULL, cx + 6 * u, cy + 160 * u);          /* left leg */
        CGPathMoveToPoint(lam, NULL, cx + 6 * u, cy + 160 * u);   CGPathAddLineToPoint(lam, NULL, cx + 132 * u, cy - 175 * u);        /* right leg */
        CGPathMoveToPoint(lam, NULL, cx - 112 * u, cy + 160 * u); CGPathAddLineToPoint(lam, NULL, cx + 6 * u, cy + 160 * u);          /* the bar over the left leg */
        CGPathRef fat = CGPathCreateCopyByStrokingPath(lam, NULL, 66 * u, kCGLineCapButt, kCGLineJoinMiter, 4);
        CGContextSaveGState(c);
        CGContextTranslateCTM(c, 0, -4 * u); CGContextAddPath(c, fat); CGContextSetFillColorWithColor(c, RGBA(255, 232, 170, 0.75).CGColor); CGContextFillPath(c);
        CGContextRestoreGState(c);
        CGContextSaveGState(c);
        CGContextAddPath(c, fat); CGContextClip(c);
        CGFloat ll[] = { 0, 1 };
        g = grad(@[RGBA(30, 16, 4, 1), RGBA(64, 38, 14, 1)], ll);
        CGContextDrawLinearGradient(c, g, CGPointMake(cx, cy + 180 * u), CGPointMake(cx, cy - 180 * u), 0); CGGradientRelease(g);
        CGContextTranslateCTM(c, 0, -9 * u);                                                             /* inner shadow on the upper edge */
        CGContextAddPath(c, fat); CGContextSetLineWidth(c, 10 * u); CGContextSetStrokeColorWithColor(c, RGBA(0, 0, 0, 0.0).CGColor);
        CGContextRestoreGState(c);

        NSData *png = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        [png writeToFile:@(argv[1]) atomically:YES];
    }
    return 0;
}
