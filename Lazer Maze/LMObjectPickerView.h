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
- (CGPoint)centerForXIndex:(unsigned int)index;
- (unsigned int)indexForPoint:(CGPoint)point;
- (void)object:(SelectableObjectType)type createAtPoint:(CGPoint)centerPoint;
- (void)pan:(UIPanGestureRecognizer *)pan;

@end

@interface LMObjectPickerView : UIView

@property (weak) IBOutlet id <LMObjectPickerDelegate> delegate;
@property (nonatomic) SelectableObjectType selectedType;
@property (strong, nonatomic) UIColor *color;

- (void)load;

@end
