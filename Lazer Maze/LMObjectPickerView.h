//
//  LMObjectPickerView.h
//  Lazer Maze
//
//  Created by Lee Danilek on 12/24/12.
//  Copyright (c) 2012 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    SelectableLazer,
    SelectableMirror,
} SelectableObjectType;

@protocol LMObjectPickerDelegate <NSObject>

- (UIBezierPath *)pathForType:(SelectableObjectType)type;
- (CGPoint)centerForYIndex:(unsigned int)index colorIndex:(unsigned int)colorIndex;
- (unsigned int)colorIndexForPoint:(CGPoint)point;
- (unsigned int)yIndexForPoint:(CGPoint)point;
- (void)object:(SelectableObjectType)type createAtPoint:(CGPoint)centerPoint withColor:(UIColor *)color;
- (void)pan:(UIPanGestureRecognizer *)pan;
- (BOOL)canMoveLazers;

@end

@interface LMObjectPickerView : UIView

@property (weak) IBOutlet id <LMObjectPickerDelegate> delegate;
@property (nonatomic) SelectableObjectType selectedType;
@property (nonatomic, strong) UIColor *selectedColor;

- (void)load;

@end
