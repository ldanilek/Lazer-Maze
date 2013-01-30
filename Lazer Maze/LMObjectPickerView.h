//
//  LMObjectPickerView.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@protocol LMObjectPickerDelegate <NSObject>

- (UIBezierPath *)pathForMirror;
- (CGPoint)centerForColorIndex:(unsigned int)colorIndex;
- (unsigned int)colorIndexForPoint:(CGPoint)point;
- (void)createMirrorAtPoint:(CGPoint)centerPoint withColor:(UIColor *)color;
- (void)pan:(UIPanGestureRecognizer *)pan;

@end

@interface LMObjectPickerView : UIView

@property (weak) IBOutlet id <LMObjectPickerDelegate> delegate;
@property (nonatomic, strong) UIColor *selectedColor;

- (void)load;

@end
