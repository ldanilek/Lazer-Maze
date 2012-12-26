//
//  LMObjectPickerView.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMObjectPickerView.h"

@interface LMObjectPickerView ()

@property (nonatomic) CGPoint center;

@end

@implementation LMObjectPickerView

- (void)pan:(UIPanGestureRecognizer *)pan {
    if (pan.state==UIGestureRecognizerStateBegan) {
        self.center = [pan locationInView:pan.view];
    }
    CGPoint translation = [pan translationInView:pan.view];
    self.center = CGPointMake(translation.x+self.center.x, translation.y+self.center.y);
    if (pan.state==UIGestureRecognizerStateEnded) {
        self.center=[self.delegate centerForXIndex:self.selectedType];
    }
    
    
    if ((self.center.y<0)&&self.selectedType<2) {
        [self.delegate object:self.selectedType createAtPoint:self.center];
        self.selectedType=100;
    }
    if (self.selectedType==100) {
        [self.delegate pan:pan];
    }
    
    [pan setTranslation:CGPointZero inView:pan.view];
    [self setNeedsDisplay];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    CGPoint point = [(UITouch *)[touches anyObject] locationInView:self];
    unsigned int index = [self.delegate indexForPoint:point];
    self.selectedType=(SelectableObjectType)index;
}

- (void)setUpPan {
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
    [self addGestureRecognizer:pan];
}

- (void)load {
    self.center = [self.delegate centerForXIndex:self.selectedType];
    [self setUpPan];
    [self setNeedsDisplay];
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    [self.color set];
    int start = 0;
    if ([self.color isEqual:[UIColor whiteColor]]) {
        start=1;
    }
    for (int n=start; n<2; n++) {
        UIBezierPath *path = [self.delegate pathForType:(SelectableObjectType)n];
        CGPoint point = [self.delegate centerForXIndex:n];
        CGPoint center = point;
        if (n==self.selectedType) {
            center = self.center;
        }
        
        [path applyTransform:CGAffineTransformMakeTranslation(center.x, center.y)];
        [path fill];
    }
    
    // Drawing code
}

@synthesize color=_color;

- (void)setColor:(UIColor *)color {
    _color=color;
    [self setNeedsDisplay];
}

- (UIColor *)color {
    if (!_color) {
        _color=[UIColor redColor];
    }
    return _color;
}

@end
