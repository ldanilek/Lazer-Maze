//
//  LMOptionsViewController.h
//  Lazer Maze
//
//  Created by Lee Danilek on 4/5/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface LMOptionsViewController : UIViewController <UIAlertViewDelegate>

@property (weak, nonatomic) IBOutlet UISwitch *grid;
- (IBAction)gridChanged:(id)sender;
@property (weak, nonatomic) IBOutlet UISwitch *colorBlind;
- (IBAction)colorBlindChanged:(id)sender;
- (IBAction)menu:(id)sender;
- (IBAction)resetProgress:(id)sender;
@property (weak, nonatomic) IBOutlet UIButton *resetProgressButton;
@property (weak, nonatomic) IBOutlet UISwitch *snapAngle;
- (IBAction)snapChanged:(id)sender;

@end
