//
//  LMOptionsInfoViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 2/26/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    OptionColorblind,
    OptionQuickRotate,
} LMOptionType;

@interface LMOptionsInfoViewController : UIViewController

@property LMOptionType optionType;

@end
