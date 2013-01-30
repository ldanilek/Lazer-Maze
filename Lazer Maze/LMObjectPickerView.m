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
        CGPoint point = self.center;
        unsigned int index = [self.delegate yIndexForPoint:point];
        unsigned int colorIndex = [self.delegate colorIndexForPoint:point];
        self.selectedColor = [[self colors] objectAtIndex:colorIndex];
        self.selectedType=(SelectableObjectType)index;
        
        self.center = [pan locationInView:pan.view];
    }
    CGPoint translation = [pan translationInView:pan.view];
    self.center = CGPointMake(translation.x+self.center.x, translation.y+self.center.y);
    if (pan.state==UIGestureRecognizerStateEnded) {
        self.center=[self.delegate centerForYIndex:self.selectedType colorIndex:[self.colors indexOfObject:self.selectedColor]];
    }
    
    if (self.selectedType!=SelectableLazer||[self.delegate canMoveLazers]) {
        if ((self.center.y<0)&&self.selectedType<2) {
            [self.delegate object:self.selectedType createAtPoint:self.center withColor:self.selectedColor];
            self.selectedType=100;
        }
        if (self.selectedType==100) {
            [self.delegate pan:pan];
        }
    }
    
    [pan setTranslation:CGPointZero inView:pan.view];
    [self setNeedsDisplay];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    CGPoint point = [(UITouch *)[touches anyObject] locationInView:self];
    self.center=point;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    self.center = [self.delegate centerForYIndex:self.selectedType colorIndex:[self.colors indexOfObject:self.selectedColor]];
}

- (void)setUpPan {
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(pan:)];
    [self addGestureRecognizer:pan];
}

- (void)load {
    self.center = [self.delegate centerForYIndex:self.selectedType colorIndex:[self.colors indexOfObject:self.selectedColor]];
    [self setUpPan];
    [self setNeedsDisplay];
}

- (NSArray *)colors {
    return @[[UIColor redColor], [UIColor yellowColor], [UIColor blueColor], [UIColor whiteColor]];
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    for (UIColor *color in [self colors]) {
        SelectableObjectType startType = SelectableLazer;
        if ([color isEqual:[UIColor whiteColor]]||(![self.delegate canMoveLazers])) {
            startType=SelectableMirror;
        }
        for (SelectableObjectType type=startType; type<2; type++) {
            
            UIBezierPath *path = [self.delegate pathForType:type];
            CGPoint point = [self.delegate centerForYIndex:type colorIndex:[self.colors indexOfObject:color]];
            CGPoint center = point;
            if (type==self.selectedType&&[self.selectedColor isEqual:color]) {
                center = self.center;
            }
            
            [path applyTransform:CGAffineTransformMakeTranslation(center.x, center.y)];
            [color set];
            [path fill];
        }
    }
}

@synthesize selectedColor=_selectedColor;

- (void)setSelectedColor:(UIColor *)color {
    _selectedColor=color;
    [self setNeedsDisplay];
}

- (UIColor *)selectedColor {
    if (!_selectedColor) {
        _selectedColor=[UIColor redColor];
    }
    return _selectedColor;
}

@end
