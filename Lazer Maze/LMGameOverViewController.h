//
//  LMGameOverViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 2/11/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "LMViewController.h"

@protocol LMGameOverPresenter <NSObject>

- (void)resetLevel;
- (void)nextLevel;
- (void)selectLevel;

@end

@interface LMGameOverViewController : UIViewController

@property (strong) UIImage *completedGameScreenshot;
@property (nonatomic, weak) id <LMGameOverPresenter> delegate;
@property (weak, nonatomic) UIImageView *screenshot;
@property (atomic) BOOL challenge;
@property (atomic) int levelIndex;
@property (atomic) BOOL nextLevelExists;

@end
