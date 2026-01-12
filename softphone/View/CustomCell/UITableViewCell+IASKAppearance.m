//
//  UITableViewCell+IASKAppearance.m
//  softphone
//
//  Created by mikhailov on 15.11.13.
//  Copyright (c) 2013 integrit. All rights reserved.
//

#import "UITableViewCell+IASKAppearance.h"

@implementation UITableViewCell (IASKAppearance)
-(void)configureAppearance {
  self.textLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:17.0f];
  self.detailTextLabel.font = [UIFont fontWithName:@"HelveticaNeue-Light" size:12.0f];
  self.detailTextLabel.textColor = [UIColor colorWithWhite:0.6f alpha:1.0f];
  self.detailTextLabel.textAlignment = NSTextAlignmentLeft;
}
@end
