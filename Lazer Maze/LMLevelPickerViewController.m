//
//  LMLevelPickerViewController.m
//  Lazer Maze
//
//  Created by Lee Danilek on 1/29/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "LMLevelPickerViewController.h"
#import "LMHeaderLayout.h"

#import "LMViewController.h"
#import "LMLevel.h"
#import "LMButtonView.h"

@interface LMLevelPickerViewController () <LMButtonDelegate, UIScrollViewDelegate>
@property (weak, nonatomic) LMButtonView *menuButton;
@property (nonatomic) CGRect pickerLayoutFrame;
@end

@implementation LMLevelPickerViewController

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    self.pager.currentPage = lround(scrollView.contentOffset.x / CGRectGetWidth(scrollView.bounds));
}

- (void)buttonPressed:(LMButtonView *)button {
    if ([button.text isEqualToString:@"Menu"]) {
        [self menu:button];
    } else {
        [self performSegueWithIdentifier:@"level" sender:button];
    }
}

- (IBAction)menu:(id)sender {
    [self.presentingViewController dismissViewControllerAnimated:YES completion:nil];
}

- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(LMButtonView *)buttonPressed {
    if ([buttonPressed isKindOfClass:[LMButtonView class]]) {
        NSString *buttonTitle = [buttonPressed text];
        int levelNumber = [buttonTitle intValue];
        if (levelNumber) {
            LMViewController *gameViewController = segue.destinationViewController;
            [gameViewController loadLevel:levelNumber type:self.levelType];
        }
    }
}

#define BUTTON_COUNT_HORIZ 4
#define BUTTON_COUNT_VERT 4
#define BUTTON_WIDTH 50
#define BUTTON_HEIGHT 70
#define TOP_PAD 72
#define BOTTOM_PAD 42
#define SIDE_PAD 30

#define IPAD_BUTTON_WIDTH 100
#define IPAD_BUTTON_HEIGHT 120
#define IPAD_SIDE_PAD 60

#define BUTTONS_PER_PAGE (BUTTON_COUNT_HORIZ * BUTTON_COUNT_VERT)

- (void)createButtonsInRect:(CGRect)safe {
    NSInteger selectedPage = self.pager.currentPage;
    [self.scrollView removeFromSuperview];
    [self.pager removeFromSuperview];
    int buttonCountHoriz = BUTTON_COUNT_HORIZ;
    int buttonCountVert = BUTTON_COUNT_VERT;
    BOOL ipad = UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPad;
    CGFloat sidePad = MIN(ipad ? IPAD_SIDE_PAD : SIDE_PAD, CGRectGetWidth(safe) / 10);
    CGFloat scrollHeight = MAX(1, CGRectGetHeight(safe) - TOP_PAD - BOTTOM_PAD);
    CGFloat width = CGRectGetWidth(safe);
    CGFloat buttonWidth = MIN(ipad ? IPAD_BUTTON_WIDTH : BUTTON_WIDTH, (width - 2 * sidePad) / buttonCountHoriz);
    CGFloat buttonHeight = MIN(ipad ? IPAD_BUTTON_HEIGHT : BUTTON_HEIGHT, scrollHeight / buttonCountVert);
    
    CGFloat horizSpacing = (width - sidePad*2 - buttonWidth)/(buttonCountHoriz-1) - buttonWidth;
    CGFloat vertSpacing = (scrollHeight - buttonHeight)/(buttonCountVert-1) - buttonHeight;
    
    UIScrollView *scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(CGRectGetMinX(safe), CGRectGetMinY(safe) + TOP_PAD, width, scrollHeight)];
    scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    int totalButtonCount = self.levelType==LMLevelClear?MAX_CLEAR_LEVEL:MAX_LEVEL;
    int buttonsPerPage = BUTTONS_PER_PAGE;
    int buttonPages = totalButtonCount/buttonsPerPage;
    scrollView.contentSize = CGSizeMake(width*buttonPages, scrollHeight);
    scrollView.pagingEnabled=YES;
    for (int buttonPage = 0; buttonPage<buttonPages; buttonPage++) {
        for (int buttonHorizIndex = 0; buttonHorizIndex<buttonCountHoriz; buttonHorizIndex++) {
            CGFloat x = sidePad+buttonHorizIndex*(horizSpacing+buttonWidth) + buttonPage*width;
            for (int buttonVertIndex=0; buttonVertIndex<buttonCountVert; buttonVertIndex++) {
                CGFloat y = buttonVertIndex*(vertSpacing+buttonHeight);
                LMButtonView *button = [[LMButtonView alloc] initWithFrame:CGRectMake(x, y, buttonWidth, buttonHeight)];
                button.delegate=self;
                button.text=[NSString stringWithFormat:@"%d", buttonVertIndex*buttonCountHoriz+buttonHorizIndex+1+buttonsPerPage*buttonPage];
                button.textColor=[UIColor blackColor];
                double fontsize =25+15*(UIUserInterfaceIdiomPad==UIDevice.currentDevice.userInterfaceIdiom);
                button.font=[UIFont fontWithName:LAZER_MAZE_FONT size:fontsize];
                if (UIUserInterfaceIdiomPad==UIDevice.currentDevice.userInterfaceIdiom) {
                    button.radius=40;
                }
                //1-(buttonVertIndex+buttonHorizIndex)/7.
                if (self.levelType==LMLevelClear) {
                    button.buttonColor=[UIColor colorWithRed:buttonVertIndex/4. green:buttonVertIndex/4. blue:1 alpha:1];
                }
                else {
                    button.buttonColor=[UIColor colorWithRed:0 green:(buttonHorizIndex-buttonVertIndex+4)/7. blue:(buttonVertIndex+buttonHorizIndex)/7. alpha:1];
                }
                [scrollView addSubview:button];
            }
        }
    }
    scrollView.showsHorizontalScrollIndicator=NO;
    UIPageControl *pager = [[UIPageControl alloc] initWithFrame:CGRectMake(CGRectGetMinX(safe), CGRectGetMaxY(safe)-BOTTOM_PAD, width, BOTTOM_PAD)];
    pager.numberOfPages=buttonPages;
    pager.currentPage=selectedPage;
    [pager addTarget:self action:@selector(changePages) forControlEvents:UIControlEventValueChanged];
    self.pager=pager;
    pager.hidesForSinglePage=YES;
    [self.view addSubview:pager];
    [self.view addSubview:scrollView];
    scrollView.delegate=self;
    self.scrollView=scrollView;
    scrollView.contentOffset = CGPointMake(width * selectedPage, 0);
    [self updateButtonProgress];
}

- (void)changePages {
    [self.scrollView setContentOffset:CGPointMake(CGRectGetWidth(self.scrollView.bounds) * self.pager.currentPage, 0) animated:YES];
}

#define ALPHA_UNAVAILABLE .4

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self updateButtonProgress];
}

- (void)updateButtonProgress {
    for (LMButtonView *button in self.scrollView.subviews) {
        if ([button isKindOfClass:[LMButtonView class]]&&![button.text isEqualToString:@"Menu"]) {
            BOOL available = [LMLevel completedLevel:[[button text] intValue]-1 type:self.levelType];
            [button setUserInteractionEnabled:available];
            //linear between (0,alpha) and (1,1)
            //f(x) = (1-alpha)*x + alpha
            button.alpha=(1-ALPHA_UNAVAILABLE)*available + ALPHA_UNAVAILABLE;
            BOOL challengeComplete = [LMLevel completedChallengeForLevel:[[button text] intValue] type:self.levelType];
            button.starColor = challengeComplete ? UIColor.yellowColor : nil;
            [button setNeedsDisplay];
        }
    }
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    LMButtonView *menu = [[LMButtonView alloc] initWithFrame:CGRectMake(10, 30, 60, 30)];
    menu.font =[UIFont fontWithName:LAZER_MAZE_FONT size:16];
    menu.text=@"Menu";
    menu.delegate=self;
    self.menuButton = menu;
    [self.view addSubview:menu];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect safe = LMHeaderSafeFrame(self.view);
    CGFloat leading = LMHeaderLeading(self.view);
    self.menuButton.frame = CGRectMake(leading, CGRectGetMinY(safe) + 10, 60, 30);
    for (UIView *view in self.view.subviews) {
        if ([view isKindOfClass:UILabel.class]) {
            view.frame = CGRectMake(leading + 70, CGRectGetMinY(safe), MAX(0, CGRectGetMaxX(safe) - leading - 85), 55);
        }
    }
    if (!CGRectEqualToRect(safe, self.pickerLayoutFrame)) {
        self.pickerLayoutFrame = safe;
        [self createButtonsInRect:safe];
    }
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

-(UIStatusBarStyle)preferredStatusBarStyle{
    return UIStatusBarStyleLightContent;
}

@end
