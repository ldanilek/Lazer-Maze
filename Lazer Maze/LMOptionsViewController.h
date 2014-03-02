//
//  LMOptionsViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>
@class LMButtonView;

@interface LMOptionsViewController : UIViewController <UIAlertViewDelegate>

@property (weak, nonatomic) IBOutlet UISwitch *colorBlind;
- (IBAction)colorBlindChanged:(id)sender;
- (IBAction)colorBlindInfo:(id)sender;

@property (weak, nonatomic) IBOutlet UISwitch *quickRotation;
- (IBAction)quickRotation:(UISwitch *)sender;
- (IBAction)quickRotationInfo:(id)sender;

- (IBAction)menu:(id)sender;
- (IBAction)resetProgress:(id)sender;
@property (weak, nonatomic) IBOutlet UIView *resetProgressButton;
@property (weak, nonatomic) IBOutlet LMButtonView *gameCenterButton;

@end
