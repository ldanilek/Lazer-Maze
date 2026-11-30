#import <UIKit/UIKit.h>

static inline CGRect LMHeaderSafeFrame(UIView *view) {
    CGRect safe = view.safeAreaLayoutGuide.layoutFrame;
    if (@available(iOS 26.0, *)) {
        if (view.window.windowScene && view.traitCollection.userInterfaceIdiom == UIUserInterfaceIdiomPad) {
            CGFloat top = MAX(CGRectGetMinY(safe), CGRectGetMinY(view.bounds) + 50);
            safe.size.height = MAX(0, CGRectGetMaxY(safe) - top);
            safe.origin.y = top;
        }
    }
    return safe;
}

static inline CGFloat LMHeaderLeading(UIView *view) {
    CGFloat leading = CGRectGetMinX(view.safeAreaLayoutGuide.layoutFrame) + 10;
    if (@available(iOS 26.0, *)) {
        if (view.traitCollection.userInterfaceIdiom == UIUserInterfaceIdiomPad) {
            UIViewLayoutRegion *region = [UIViewLayoutRegion marginsLayoutRegionWithCornerAdaptation:UIViewLayoutRegionAdaptivityAxisHorizontal];
            return MAX(leading, CGRectGetMinX([view layoutGuideForLayoutRegion:region].layoutFrame));
        }
    }
    return leading;
}
