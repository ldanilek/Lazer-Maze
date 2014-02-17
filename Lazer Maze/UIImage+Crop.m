//
//  UIImage+Crop.m
//  Lazer Maze
//
//  Created by Lee Danilek on 2/12/14.
//  Copyright (c) 2014 Ship Shape. All rights reserved.
//

#import "UIImage+Crop.h"

@implementation UIImage (Crop)

//code from http://stackoverflow.com/questions/158914/cropping-a-uiimage
- (UIImage *)crop:(CGRect)rect {
    if (self.scale > 1.0f) {
        rect = CGRectMake(rect.origin.x * self.scale,
                          rect.origin.y * self.scale,
                          rect.size.width * self.scale,
                          rect.size.height * self.scale);
    }
    
    CGImageRef imageRef = CGImageCreateWithImageInRect(self.CGImage, rect);
    UIImage *result = [UIImage imageWithCGImage:imageRef scale:self.scale orientation:self.imageOrientation];
    CGImageRelease(imageRef);
    return result;
}

@end
