// Deep Space screen saver: hosts the animated Tokyo Night pixel scene.
//
// ScreenSaver.framework is private, so its class is declared here and the
// framework is linked at link time only (see scripts/build-screensaver.sh).
// Importing its headers pulls in a broken private Network module.
#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>

@interface ScreenSaverView : NSView
- (instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)isPreview;
- (void)animateOneFrame;
@end

@interface SpaceSaverView : ScreenSaverView
@end

@implementation SpaceSaverView {
  WKWebView *_webView;
}

- (instancetype)initWithFrame:(NSRect)frame isPreview:(BOOL)isPreview {
  self = [super initWithFrame:frame isPreview:isPreview];
  if (self) {
    self.wantsLayer = YES;
    _webView = [[WKWebView alloc] initWithFrame:self.bounds];
    _webView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    [_webView setValue:@NO forKey:@"drawsBackground"];
    [self addSubview:_webView];

    NSURL *url = [[NSBundle bundleForClass:[SpaceSaverView class]]
        URLForResource:@"index" withExtension:@"html"];
    if (url) {
      [_webView loadFileURL:url allowingReadAccessToURL:[url URLByDeletingLastPathComponent]];
    }
  }
  return self;
}

- (void)animateOneFrame {
  // The web view animates itself.
}

@end
