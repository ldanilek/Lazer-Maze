//
//  LMButtonView.m
//  Lazer Maze
//
//  Created by Lee Danilek on 8/3/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMButtonView.h"

@interface LMButtonView ()

@property (nonatomic) BOOL depressed;

@end

@implementation LMButtonView

- (NSString *)currentTitle {
    return self.text;
}

- (UIColor *)textColor {
    if (!_textColor) {
        _textColor=[UIColor blackColor];
    }
    return _textColor;
}

- (UIFont *)font {
    if (!_font) {
        _font=[UIFont systemFontOfSize:20];
    }
    return _font;
}

- (id)initWithFrame:(CGRect)frame {
    if (self=[super initWithFrame:frame]) {
        //UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
        self.backgroundColor=[UIColor clearColor];
    }
    return self;
}

- (void)setDepressed:(BOOL)depressed {
    _depressed=depressed;
    [self setNeedsDisplay];
}

- (void)touchesBegan:(NSSet *)touches withEvent:(UIEvent *)event {
    self.depressed=YES;
}

- (void)touchesCancelled:(NSSet *)touches withEvent:(UIEvent *)event {
    self.depressed=NO;
}

- (void)touchesEnded:(NSSet *)touches withEvent:(UIEvent *)event {
    if (self.depressed) {
        self.depressed=NO;
        [self.delegate buttonPressed:self];
    }
}

#define CANCEL_DISTANCE 50
#define IPAD_CANCEL_DISTANCE 100

- (void)touchesMoved:(NSSet *)touches withEvent:(UIEvent *)event {
    int cancel = UIUserInterfaceIdiomPad==UI_USER_INTERFACE_IDIOM() ? IPAD_CANCEL_DISTANCE: CANCEL_DISTANCE;
    UITouch *touch = [touches anyObject];
    CGPoint touchplace = [touch locationInView:self];
    self.depressed=CGRectContainsPoint(self.bounds, touchplace) || sqrt(pow(touchplace.x-self.bounds.size.width/2, 2)+pow(touchplace.y-self.bounds.size.height/2, 2))<cancel;
}

- (UIColor *)buttonColor {
    if (!_buttonColor) {
        _buttonColor=[UIColor whiteColor];
    }
    return _buttonColor;
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    self.backgroundColor=[UIColor clearColor];
    [self.buttonColor setFill];
    UIBezierPath *roundedRect = [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:10];
    [roundedRect fill];
    if (!self.depressed) {
        [self.textColor set];
        CGSize size = [self.text sizeWithFont:self.font];
        CGPoint topLeft = CGPointMake(self.bounds.size.width/2-size.width/2, self.bounds.size.height/2-size.height/2);
        [self.text drawAtPoint:topLeft withFont:self.font];
    }
}

@end
