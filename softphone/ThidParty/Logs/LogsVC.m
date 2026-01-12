//
//  LogsVC.m
//  alle-ios
//
//  Created by Stas Okunskiy on 06.01.17.
//  Copyright © 2017 Stas Okunskiy. All rights reserved.
//

#import "LogsVC.h"
#import "AppDelegate.h"
#import "DDFileReader.h"
#import "Tools.h"

@interface LogsVC () {
    UITextField *searchTextField;
    NSTimer * timer;
}
@property (weak, nonatomic) IBOutlet UIButton *refreshBtn;
@property (weak, nonatomic) IBOutlet UISearchBar *searchBar;
- (IBAction)onRefreshBtn:(id)sender;

@end

@implementation LogsVC

@synthesize textView = _textView;

- (IBAction)backDown:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)updateLogs:(id)sender {
    
    _textView.text = @"";
    
    NSMutableString *readText = [[NSMutableString alloc] init];
    DDFileLogger *fileLogger = [[DDFileLogger alloc] init];
   // DDLogDebug(@"fileLogger: %@", fileLogger.currentLogFileInfo);
    
    DDFileReader * reader = [[DDFileReader alloc] initWithFilePath:fileLogger.currentLogFileInfo.filePath];
    /****/
    long i = 0;
    NSString * line = nil;
    while ((line = [reader readLine])) {
        // DDLogDebug(@"read line: %@", line);
        [readText appendString:line];
        i++;
    }
    
    
    // DDFileReader * reader = [[DDFileReader alloc] initWithFilePath:fileLogger.currentLogFileInfo.filePath];
    //    [reader enumerateLinesUsingBlock:^(NSString * line, BOOL * stop) {
    //       // DDLogDebug(@"- : %@", line);
    //        [readText appendString:line];
    //
    //    }];
    
    _textView.text = readText;
    [self scrollTextViewToBottom:_textView];
    

}

- (void) startTimer{
    self.refreshBtn.selected = YES;
    
    if (!timer) {
        timer =  [NSTimer scheduledTimerWithTimeInterval:1.5f
                                                  target:self
                                                selector:@selector(onTimer:)
                                                userInfo:nil
                                                 repeats:YES];
        [self onTimer:timer];
    }
    
}

- (void) onTimer:(NSTimer *)theTimer {
    _textView.text = @"";
    
    NSMutableString *readText = [[NSMutableString alloc] init];
    DDFileLogger *fileLogger = [[DDFileLogger alloc] init];
    // DDLogDebug(@"fileLogger: %@", fileLogger.currentLogFileInfo);
    
    DDFileReader * reader = [[DDFileReader alloc] initWithFilePath:fileLogger.currentLogFileInfo.filePath];
    /****/
    long i = 0;
    NSString * line = nil;
    while ((line = [reader readLine])) {
        // DDLogDebug(@"read line: %@", line);
        [readText appendString:line];
        i++;
    }
    
    
    _textView.text = readText;
    [self scrollTextViewToBottom:_textView];
    
    NSLog(@"onTimer refresh");
}

- (void) stopTimer {
    self.refreshBtn.selected = NO;
    if ([timer isValid]) {
        [timer invalidate];
        timer = nil;
    }
}

- (IBAction)infoDirLogs:(id)sender {
    
    [_textView setText:@""];
    DDFileLogger *fileLogger = [[DDFileLogger alloc] init];
  //  DDLogDebug(@"fileLogger: %@ \n", fileLogger.currentLogFileInfo);
    DDLogFileManagerDefault *fm = fileLogger.logFileManager;
    //DDLogDebug(@"logsDirectory: %@ \n", fm.logsDirectory );
  
    NSArray* dirs = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:fm.logsDirectory
                                                                        error:NULL];
    NSMutableArray *files = [[NSMutableArray alloc] init];
    NSMutableString *readText = [[NSMutableString alloc] init];
    [dirs enumerateObjectsUsingBlock:^(id obj, NSUInteger idx, BOOL *stop) {
        NSString *filename = (NSString *)obj;
        NSString *extension = [[filename pathExtension] lowercaseString];
        if ([extension isEqualToString:@"log"]) {
            [files addObject:[fm.logsDirectory stringByAppendingPathComponent:filename]];
            [readText appendString:[fm.logsDirectory stringByAppendingPathComponent:filename]];
            [readText appendString:@"\n"];
        }
        
        DDLogDebug(@"files: %@", files);

        [readText appendString:@"\n"];
        [readText appendString:[NSString stringWithFormat:@"Files count: %lu", (unsigned long)files.count]];
        self->_textView.text = readText;
    }];
    
    //DDLogDebug(@"fileName: %@", fileLogger.currentLogFileInfo.fileName);
    //DDLogDebug(@"filePath: %@", fileLogger.currentLogFileInfo.filePath);

//
//
//    for (id object in atributes) {
//        [readText appendString:object];
//    }
//    
//    _textView.text = readText;
//    [self scrollTextViewToBottom:_textView];

//    [DDLog removeAllLoggers];
//    [[AppDelegate shared] initLogHistory];
//
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    [self changeText:textField.text];
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField{
    [self changeText:textField.text];
    return YES;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self changeText:textField.text];
    return YES;
}

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string{
    
    if ([textField.text length]==1 && [string length]==0) {
        [self changeText:string];
        return YES;
    }else{
        [self changeText:[NSString stringWithFormat:@"%@%@", textField.text, string]];
        return YES;
    }
}

- (void) changeText:(NSString *)text{
    if ([text length]) {
        [self searchFoLogs:text];
    }
}

- (void) searchFoLogs:(NSString *)searchString {
    NSRange textRange;
    NSRange searchRange = NSMakeRange(0, [_textView.text length]);
    
    textRange = [_textView.text rangeOfString:searchString
                                      options:NSCaseInsensitiveSearch
                                        range:searchRange];
    
    if ( textRange.location == NSNotFound ) {
        DDLogDebug(@" NSNotFound text : %@ \n", searchTextField.text);
        
    } else {
        _textView.selectedRange = textRange;
        [_textView scrollRangeToVisible:textRange];
    }
}

- (void)searchBar:(UISearchBar *)searchBar textDidChange:(NSString *)searchText{
    if ([searchBar.text length]==1 && [searchText length]==0) {
        [self changeText:searchText];
    }else{
        [self changeText:[NSString stringWithFormat:@"%@%@", searchBar.text, searchText]];
    }
}

static BOOL buttonSelected = NO;
- (IBAction)searchLogs:(id)sender {

    if (buttonSelected){
        buttonSelected = NO;
   /*     CGRect frame = self.textView.frame;
        frame.origin.y = self.textView.frame.origin.y + self.searchBar.frame.origin.y;
        frame.size.height = frame.size.height + self.searchBar.frame.size.height;
        self.textView.frame = frame; */
        self.searchBar.hidden = YES;
        [self.searchBar resignFirstResponder];
    }else{
        [self stopTimer];
        buttonSelected = YES;
/*        CGRect frame = self.textView.frame;
        frame.origin.y = self.textView.frame.origin.y - self.searchBar.frame.origin.y;
        frame.size.height = frame.size.height - self.searchBar.frame.size.height;
        self.textView.frame = frame;
 */
        [self.searchBar becomeFirstResponder];
        self.searchBar.hidden = NO;

    }
    
#if 0
    if (!searchTextField) {
        searchTextField = [[UITextField alloc] initWithFrame:CGRectMake(30, 0, self.view.frame.size.width - 120,
                                                                   self.navigationController.navigationBar.frame.size.height)];
        
        [searchTextField setFont:[UIFont fontWithName:@"DINPro-Regular" size:15]];
        [searchTextField setBackgroundColor:[UIColor clearColor]];
        [searchTextField setTintColor:[UIColor whiteColor]];
        [searchTextField setTextColor:[UIColor whiteColor]];
        [searchTextField setClearButtonMode:UITextFieldViewModeWhileEditing];
        
        [searchTextField setDelegate:self];
        [searchTextField becomeFirstResponder];
        [self.navigationController.navigationBar addSubview:searchTextField];

    }
#endif
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [_textView setText:@""];
    
    self.searchBar.delegate = self;
//    CGRect frame = self.textView.frame;
//    frame.origin.y = self.textView.frame.origin.y - self.searchBar.frame.origin.y;
//    frame.size.height = self.textView.frame.size.height + self.searchBar.frame.size.height;
    self.searchBar.hidden = YES;
 //   self.textView.frame = frame;
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [searchTextField removeFromSuperview];
    UIImage *background = [[Tools shared] bagImage:self.view.frame.size];
    [self.view setBackgroundColor:[UIColor colorWithPatternImage:background]];
    
    

}

- (void) viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    _textView.text = @"";
    
    NSMutableString *readText = [[NSMutableString alloc] init];
    DDFileLogger *fileLogger = [[DDFileLogger alloc] init];
   //
    
  //  DDLogDebug(@"fileLogger: %@", fileLogger.currentLogFileInfo);
    
    DDFileReader * reader = [[DDFileReader alloc] initWithFilePath:fileLogger.currentLogFileInfo.filePath];
    /****/
    long i = 0;
     NSString * line = nil;
     while ((line = [reader readLine])) {
        // DDLogDebug(@"read line: %@", line);
         [readText appendString:line];
         i++;
     }
     
    
    // DDFileReader * reader = [[DDFileReader alloc] initWithFilePath:fileLogger.currentLogFileInfo.filePath];
//    [reader enumerateLinesUsingBlock:^(NSString * line, BOOL * stop) {
//       // DDLogDebug(@"- : %@", line);
//        [readText appendString:line];
//
//    }];
    
    _textView.text = readText;
    [self scrollTextViewToBottom:_textView];


}

- (void) viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    
    [self stopTimer];
}

-(void)scrollTextViewToBottom:(UITextView *)textView {
    if(textView.text.length > 0 ) {
        NSRange bottom = NSMakeRange(textView.text.length -1, 1);
        [textView scrollRangeToVisible:bottom];
    }
    
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.

}

- (IBAction)onRefreshBtn:(id)sender {
    if (self.refreshBtn.isSelected) {
        self.refreshBtn.selected = NO;
        [self stopTimer];
    }else{
        self.refreshBtn.selected = YES;
        [self performSelector:@selector(startTimer) withObject:nil afterDelay:1];
    }

}

@end
