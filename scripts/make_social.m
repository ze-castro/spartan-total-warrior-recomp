/* Draws assets/social-preview.png (1280x640, the size GitHub wants for a repository's social preview) from assets/logo.png.
 *   clang -fobjc-arc -framework Cocoa -o /tmp/make_social scripts/make_social.m && /tmp/make_social assets/logo.png assets/social-preview.png
 */
#import <Cocoa/Cocoa.h>
#define RGBA(r, g, b, a) [NSColor colorWithSRGBRed:(r) / 255.0 green:(g) / 255.0 blue:(b) / 255.0 alpha:(a)]
int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 3) { fprintf(stderr, "usage: make_social logo.png out.png\n"); return 1; }
        int W = 1280, H = 640;
        NSImage *logo = [[NSImage alloc] initWithContentsOfFile:@(argv[1])];
        NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:W pixelsHigh:H bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:32];
        [NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:rep]];
        NSRect all = NSMakeRect(0, 0, W, H);
        [[[NSGradient alloc] initWithStartingColor:RGBA(14, 28, 70, 1) endingColor:RGBA(3, 6, 18, 1)] drawInRect:all angle:-90];
        [[[NSGradient alloc] initWithColors:@[RGBA(110, 170, 255, 0.55), RGBA(60, 110, 230, 0.20), RGBA(30, 70, 200, 0.0)]] drawFromCenter:NSMakePoint(W / 2, 330) radius:0 toCenter:NSMakePoint(W / 2, 330) radius:560 options:0];
        NSBezierPath *line = [NSBezierPath bezierPathWithRect:NSMakeRect(60, 70, W - 120, 1)];
        [RGBA(132, 176, 246, 0.5) setFill]; [line fill];
        [logo drawInRect:NSMakeRect(W / 2 - 470, 170, 940, 313) fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1];
        NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new]; ps.alignment = NSTextAlignmentCenter;
        NSDictionary *a1 = @{ NSFontAttributeName: [NSFont fontWithName:@"Optima-Bold" size:34], NSForegroundColorAttributeName: RGBA(244, 236, 214, 1), NSKernAttributeName: @4, NSParagraphStyleAttributeName: ps };
        NSDictionary *a2 = @{ NSFontAttributeName: [NSFont fontWithName:@"Optima-Regular" size:24], NSForegroundColorAttributeName: RGBA(150, 172, 214, 1), NSKernAttributeName: @3, NSParagraphStyleAttributeName: ps };
        [@"PLAY IT NATIVELY ON YOUR MAC" drawInRect:NSMakeRect(0, 108, W, 44) withAttributes:a1];
        [@"XBOX STATIC RECOMPILATION  ·  APPLE SILICON  ·  METAL  ·  60 FPS  ·  16:9 TO 4K" drawInRect:NSMakeRect(0, 30, W, 34) withAttributes:a2];
        [[rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:@(argv[2]) atomically:YES];
    }
    return 0;
}
