/* The launcher's look: the game's own menu mood (deep blue smoky clouds, a cold glow, carved rune bands along the top and bottom, pale
 * sand-gold lettering) drawn entirely in code. No game art is used or shipped: the clouds are generated noise and the runes are vector shapes.
 * Everything here is cosmetic: the launcher's behaviour lives in display_metal.m and launcher_pad.m. */
#ifndef STW_LAUNCHER_UI_H
#define STW_LAUNCHER_UI_H
#import <Cocoa/Cocoa.h>

#define STW_BAND_TOP 38           /* height of the rune band at the top / bottom edge of the window */
#define STW_BAND_BOTTOM 42

/* palette */
NSColor *stw_gold(void);          /* pale sand-gold: headings (the logo's colour) */
NSColor *stw_gold_hi(void);       /* near white: selected / emphasised text */
NSColor *stw_edge(CGFloat alpha); /* cold blue-white used for outlines and glints */
NSColor *stw_text(void);
NSColor *stw_muted(void);
NSColor *stw_ok(void);
NSColor *stw_bad(void);
NSFont *stw_heading(CGFloat size);                /* Optima Bold, wide-set capitals */
NSFont *stw_body(CGFloat size, BOOL bold);

typedef NS_ENUM(int, StwLabelStyle) { StwLabelBody, StwLabelField, StwLabelSection, StwLabelNote, StwLabelTitle };
NSTextField *stw_label(NSString *text, NSRect frame, StwLabelStyle style, NSView *parent);    /* parent may be nil */
NSAttributedString *stw_caps(NSString *text, NSFont *font, NSColor *color, CGFloat kern);     /* letter-spaced */

@interface StwBackdrop : NSView @end                  /* the window background: generated clouds and glow, rune bands top and bottom */
@interface StwCard : NSView @property (assign) BOOL solid; @end     /* a dark glass panel with a thin blue outline */
@interface StwStripes : NSView @property (assign) CGFloat rowHeight; @end /* faint alternating rows behind a list */

@interface StwButton : NSButton
@property (assign) BOOL primary;
+ (instancetype)stwTitle:(NSString *)title primary:(BOOL)primary target:(id)target action:(SEL)action;
@end
@interface StwCheck : NSButton
+ (instancetype)stwTitle:(NSString *)title target:(id)target action:(SEL)action;
@end
@interface StwSlider : NSSlider
+ (instancetype)stwValue:(double)v min:(double)lo max:(double)hi target:(id)target action:(SEL)action;
@end
@interface StwPopup : NSPopUpButton @end
@interface StwProgress : NSView
@property (assign) double doubleValue, minValue, maxValue;
@property (assign) BOOL indeterminate;
@end
@interface StwTabBar : NSView
@property (copy) void (^onSelect)(NSInteger index);
@property (assign) NSInteger selected;
- (instancetype)initWithFrame:(NSRect)f titles:(NSArray<NSString *> *)titles;
@end

NSScrollView *stw_scroll(NSRect frame);               /* transparent scroll view with light scrollers */
#endif
