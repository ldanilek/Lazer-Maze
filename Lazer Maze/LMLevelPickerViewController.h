//
//  LMLevelPickerViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LMLevel.h"

@interface LMLevelPickerViewController : UIViewController

- (IBAction)menu:(id)sender;
@property (nonatomic) LMLevelType levelType;
@property (nonatomic) IBOutlet UIPageControl *pager;
@property (nonatomic) IBOutlet UIScrollView *scrollView;

@end
