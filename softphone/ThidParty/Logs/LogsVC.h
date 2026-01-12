//
//  LogsVC.h
//  alle-ios
//
//  Created by Stas Okunskiy on 06.01.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface LogsVC : UIViewController <UITextViewDelegate,UITextFieldDelegate, UISearchBarDelegate>

@property (weak, nonatomic) IBOutlet UITextView *textView;

- (IBAction)backDown:(id)sender;
- (IBAction)infoDirLogs:(id)sender;
- (IBAction)searchLogs:(id)sender;

@end
