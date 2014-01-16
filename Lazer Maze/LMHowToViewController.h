//
//  LMHowToViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

typedef enum {
    LMHowToInfo,
    LMAboutPhysicsInfo
}LMInfoType;

@interface LMHowToViewController : UIViewController

@property (nonatomic, weak) IBOutlet UITextView *instructions;
@property (nonatomic) LMInfoType type;
@property (nonatomic, weak) IBOutlet UILabel *dontPanic;

@end
