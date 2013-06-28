//
//  LMView.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/20/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    DisplayHighlights,
    DisplaySelected,
    DisplayChanging,
    DisplayUnchanging,
    DisplayGrid,
} ViewType;

@class LMView;

@protocol InterpreterProtocol <NSObject>

- (NSArray *)pathColorsForView:(LMView *)view;
- (UIBezierPath *)strokedPathForView:(LMView *)view index:(int)n; //only if changing (this is the crosshairs and the beams)
- (BOOL)gameIsOver;
- (NSArray *)strokedPathColorsForView:(LMView *)view;
- (NSString *)identifierForIndex:(int)index forView:(LMView *)view;//color blind string

@end



@interface LMView : UIView

@property (weak, nonatomic) IBOutlet id <InterpreterProtocol> interpreter;
@property (nonatomic) ViewType type;

@property (nonatomic, readonly, getter = isChanging) BOOL changing;
@property BOOL hasDrawn;

- (void)update;

//designated initializer
- (id)initWithFrame:(CGRect)frame type:(ViewType)type interpreter:(id <InterpreterProtocol>)interpreter;

@end