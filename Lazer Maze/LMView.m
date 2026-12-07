//
//  LMView.m
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import "LMView.h"

@interface LMView ()

@end

@implementation LMView

- (BOOL)isChanging {
    return self.type==DisplaySelected||self.type==DisplayChanging||self.type==DisplayHighlights;
}

- (id)initWithFrame:(CGRect)frame type:(ViewType)type interpreter:(id<InterpreterProtocol>)interpreter {
    if (self = [super initWithFrame:frame]) {
        self.type = type;
        self.backgroundColor=[UIColor clearColor];
        self.interpreter=interpreter;
        self.userInteractionEnabled=NO;
    }
    return self;
}

- (void)update {
    if (self.changing) {
        [self setNeedsDisplay];
    } else if (!self.hasDrawn) {
        [self setNeedsDisplay];
    } else {
        NSLog(@"don't update");
    }
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    CGContextRef context = UIGraphicsGetCurrentContext();
    
    /*
    NSArray *pathColors = [self.interpreter strokedPathColorsForView:self];
    NSArray*paths = pathColors[0];
    NSArray*colors = pathColors[1];
    for (int n=0; n<paths.count; n++) {
        UIColor *color = colors[n];
        UIBezierPath *path = paths[n];
        [color set];
        [path stroke];
    }
    */
    NSArray *pathColors = [self.interpreter pathColorsForView:self];
    NSArray *paths = pathColors[0];
    NSArray *colors = pathColors[1];
    NSArray *strokes;
    if (pathColors.count>2) {
        strokes = pathColors[2];
    }
    for (int n=0; n<paths.count; n++) {
        UIColor *color = colors[n];
        if (self.type==DisplayHighlights) {
            CGContextSetShadowWithColor(context, CGSizeZero, 3, [color CGColor]);
        }
        
        NSSet *strokePaths = [self.interpreter strokedPathColorsForView:self index:n];
        for (NSArray *strokePath in strokePaths) {
            [strokePath[1] setStroke];
            [strokePath[0] stroke];
        }
        
        UIBezierPath *path = paths[n];
        [color set];
        if ([strokes[n] boolValue]) {
            [path stroke];
        } else {
            [path fill];
        }
    }
    //do this next because color blind identifier should be above the paths
    for (int n=0; n<paths.count; n++) {
        UIBezierPath *path = paths[n];
        CGPoint centerPt;
        NSString *identifier = [self.interpreter identifierForIndex:n forView:self point:&centerPt];
        if (identifier) {
            int fontSize = UIDevice.currentDevice.userInterfaceIdiom==UIUserInterfaceIdiomPad ? 20:10;
            if (path.bounds.origin.x<5000) {//this might be infinite
                centerPt=path.bounds.origin;
            } else {
                NSLog(@"huh");
            }
            [identifier drawAtPoint:centerPt withAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:fontSize], NSForegroundColorAttributeName:UIColor.whiteColor}];
        }
    }
    
    self.hasDrawn=YES;
}


@end
