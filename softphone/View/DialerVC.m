//
//  DialerVC.m
//  x-phone
//
//  Created by Stas Okunskiy on 24.08.17.
//  Copyright © 2017 Svetets. All rights reserved.
//

#import "DialerVC.h"
#import "AppDelegate.h"
#import "Show.h"
#import "StyleApp.h"
//#import "PusherDelegate.h"
#import "ZipArchive.h"
#import "LogsVC.h"
#import "Parsed.h"
#import "Tools.h"


static NSString * const kContactType = @"ContactType";
static NSString * const kContactData = @"ContactData";


@interface DialerVC () {
    BOOL isKeyboardShown;
}

@property (nonatomic, strong) NSString * currentInput;
@property (nonatomic, strong) AVAudioPlayer * audioPlayer;

@property (nonatomic, weak) IBOutlet UIView * viewAutoSearch;
@property (nonatomic, weak) IBOutlet UIView * viewInput;
@property (nonatomic, weak) IBOutlet UIView * viewCallButtons;
@property (nonatomic, weak) IBOutlet UIView * viewDialButtons;
@property (nonatomic, weak) IBOutlet UITableView * searchResults;
@property (weak, nonatomic) IBOutlet TextFieldTint *textField;
@property (nonatomic, weak) IBOutlet UIButton * bn0;
@property (nonatomic, weak) IBOutlet UIButton * bn1;
@property (nonatomic, weak) IBOutlet UIButton * bn2;
@property (nonatomic, weak) IBOutlet UIButton * bn3;
@property (nonatomic, weak) IBOutlet UIButton * bn4;
@property (nonatomic, weak) IBOutlet UIButton * bn5;
@property (nonatomic, weak) IBOutlet UIButton * bn6;
@property (nonatomic, weak) IBOutlet UIButton * bn7;
@property (nonatomic, weak) IBOutlet UIButton * bn8;
@property (nonatomic, weak) IBOutlet UIButton * bn9;
@property (nonatomic, weak) IBOutlet UIButton * bnStar;
@property (nonatomic, weak) IBOutlet UIButton * bnMesh;
@property (nonatomic, weak) IBOutlet UIButton * bnAudioCall;
@property (nonatomic, weak) IBOutlet UIButton * bnVideoCall;
@property (nonatomic, weak) IBOutlet UINavigationItem * customNavigationItem;
@property (nonatomic, weak) UITapGestureRecognizer * dismissTapRecognizer;
@property (nonatomic, strong) NSFetchedResultsController * fetchedResultsController;
@property (strong, nonatomic) UIView *keyboardView;
- (IBAction) onClick: (id) sender;
- (IBAction) onLongPress:(id)sender;
@end

enum TableCellTagType {
    Title = 100,
    Details,
};

@implementation DialerVC

@synthesize textField;
@synthesize bn0;
@synthesize bn1;
@synthesize bn2;
@synthesize bn3;
@synthesize bn4;
@synthesize bn5;
@synthesize bn6;
@synthesize bn7;
@synthesize bn8;
@synthesize bn9;
@synthesize bnStar;
@synthesize bnMesh;
@synthesize bnAudioCall;
@synthesize bnVideoCall;
@synthesize viewInput;
@synthesize viewCallButtons;
@synthesize viewAutoSearch;
@synthesize viewDialButtons;
@synthesize searchResults;
@synthesize currentInput;
@synthesize audioPlayer;

@synthesize oldBottomViewConstraint;

static NSString * const kAutoSearchResultCell = @"AutoSearchResultCell";
SettingsPresenter* settingsPresenter;

#pragma mark - Initialization
- (void)viewDidLoad {
    [super viewDidLoad];
    
    
    if (is_iPad){
        LogsVC *detaly = [self.storyboard instantiateViewControllerWithIdentifier:@"LogsVC"];
        [self.splitViewController showDetailViewController:detaly sender:self];
    }
    
    // Do any additional setup after loading the view.
    UILongPressGestureRecognizer * longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    [self.bn0 addGestureRecognizer:longPress];
    
    settingsPresenter = [[SettingsPresenter alloc] init];
    
    // custom table view cells
    [self.searchResults registerNib:[UINib nibWithNibName:@"CommonTableViewCell" bundle:nil] forCellReuseIdentifier:kAutoSearchResultCell];
    
    [self configureAppearance];
    [self registerForKeyboardNotifications];
    [self configureTextField];
    
    [self.searchResults setDelegate:self];
    [self showVideoCallButton:YES];
    
    //AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    self.fetchedResultsController = [[FetchedResultsManager sharedManager] fetchedVcardsWithNumberSearchString:@""];
    
    [self presetLocalisation];
    [self presetStyle];
    
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector:@selector(onDatabaseUpdate:)
                                                 name: kContactsDidChangeNotification
                                               object: nil];
    
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    if (isNeedVideo) {
           XLog(@"\n\n Video button true \n\n");
        self.bnVideoCall.hidden = NO;
        CGRect viewCallButtonsFrame = self.viewCallButtons.frame;
        CGRect audioBtnFrame = self.bnAudioCall.frame;
        CGRect videoBtnFrame = self.bnVideoCall.frame;

       audioBtnFrame.size.width = viewCallButtonsFrame.size.width/2 - 12;
        self.bnAudioCall.frame = audioBtnFrame;
        
        videoBtnFrame.size.width = viewCallButtonsFrame.size.width/2 - 12;
        videoBtnFrame.origin.x = viewCallButtonsFrame.size.width/2 + 4;
        self.bnVideoCall.frame = videoBtnFrame;
        
    }else{
           XLog(@"\n\n Video button false \n\n");
           self.bnVideoCall.hidden = YES;
           CGRect viewCallButtonsFrame = self.viewCallButtons.frame;
           CGRect audioBtnFrame = self.bnAudioCall.frame;
           audioBtnFrame.size.width = viewCallButtonsFrame.size.width - 16;
           self.bnAudioCall.frame = audioBtnFrame;
    }
}


- (void) presetLocalisation {
    [self setTitle:NSLocalizedString(@"Dialer", @"Dialer")];
    [self.bnAudioCall setTitle:NSLocalizedString(@" AudioCall", @" audio") forState:UIControlStateNormal];
    [self.bnVideoCall setTitle:NSLocalizedString(@" VideoCall", @" video") forState:UIControlStateNormal];
    [self.textField setPlaceholder:NSLocalizedString(@"Input Number", @"enter number")];
}

- (void) presetStyle {
    self.bnAudioCall.backgroundColor = StyleApp.greenColor;
    self.bnVideoCall.backgroundColor = StyleApp.blueColor;
    self.searchResults.backgroundColor = StyleApp.navigationColor;
    // searchResults text & background color set in cellForRowAtIndexPath
    self.viewCallButtons.backgroundColor = StyleApp.navigationColor;
    self.viewInput.backgroundColor = StyleApp.navigationColor;
    self.mainView.backgroundColor = StyleApp.navigationColor;
    [self.textField setTextColor:StyleApp.defaultTextColor];
    self.viewInput.layer.borderWidth = 0.0;
    self.viewCallButtons.layer.borderWidth = 0.0;
    
    [self.bn0 setBackgroundColor:StyleApp.navigationColor];
    [self.bn1 setBackgroundColor:StyleApp.navigationColor];
    [self.bn2 setBackgroundColor:StyleApp.navigationColor];
    [self.bn3 setBackgroundColor:StyleApp.navigationColor];
    [self.bn4 setBackgroundColor:StyleApp.navigationColor];
    [self.bn5 setBackgroundColor:StyleApp.navigationColor];
    [self.bn6 setBackgroundColor:StyleApp.navigationColor];
    [self.bn7 setBackgroundColor:StyleApp.navigationColor];
    [self.bn8 setBackgroundColor:StyleApp.navigationColor];
    [self.bn9 setBackgroundColor:StyleApp.navigationColor];
    [self.bnMesh setBackgroundColor:StyleApp.navigationColor];
    [self.bnStar setBackgroundColor:StyleApp.navigationColor];
    
    [self.textField setColorButtonClearNormal:UIColor.whiteColor];
    [self.textField setColorButtonClearHighlighted:UIColor.whiteColor];
    
    // left textfield padding are set here
    UIView *paddingView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 20, self.textField.frame.size.height)];
    textField.leftView = paddingView;
    self.textField.leftViewMode = UITextFieldViewModeAlways;
    self.textField.layer.cornerRadius = 4;
}

- (void) viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    DDLogDebug(@"numPad | viewWillDisappear");
    [self buttonEnable];
}

- (void) playDtmf: (NSString *) symbol
{
    NSString * fileName = nil;
    if( [symbol isEqualToString:@"0" ]){
        fileName = @"key0";
    } else if ([symbol isEqualToString:@"1"]) {
        fileName = @"key1";
    } else if ([symbol isEqualToString:@"2"]) {
        fileName = @"key2";
    } else if ([symbol isEqualToString:@"3"]) {
        fileName = @"key3";
    } else if ([symbol isEqualToString:@"4"]) {
        fileName = @"key4";
    } else if ([symbol isEqualToString:@"5"]) {
        fileName = @"key5";
    } else if ([symbol isEqualToString:@"6"]) {
        fileName = @"key6";
    } else if ([symbol isEqualToString:@"7"]) {
        fileName = @"key7";
    } else if ([symbol isEqualToString:@"8"]) {
        fileName = @"key8";
    } else if ([symbol isEqualToString:@"9"]) {
        fileName = @"key9";
    } else if ([symbol isEqualToString:@"*"]) {
        fileName = @"keystar";
    } else if ([symbol isEqualToString:@"#"]) {
        fileName = @"keyhash";
    }
    
#if 1
    NSURL * url = [[NSBundle mainBundle] URLForResource:fileName withExtension:@"wav"];
    NSError * error = nil;
    self.audioPlayer = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
    [self.audioPlayer play];
#endif
}

- (void) configureAppearance
{
    
    self.textField.layer.borderWidth = 1.0f;
    self.bn0.layer.borderWidth =
    self.bn1.layer.borderWidth =
    self.bn2.layer.borderWidth =
    self.bn3.layer.borderWidth =
    self.bn4.layer.borderWidth =
    self.bn5.layer.borderWidth =
    self.bn6.layer.borderWidth =
    self.bn7.layer.borderWidth =
    self.bn8.layer.borderWidth =
    self.bn9.layer.borderWidth =
    self.bnStar.layer.borderWidth =
    self.bnMesh.layer.borderWidth =
    self.viewCallButtons.layer.borderWidth =
    self.viewInput.layer.borderWidth = .5f;
    
    self.textField.layer.borderColor =
    self.bn0.layer.borderColor =
    self.bn1.layer.borderColor =
    self.bn2.layer.borderColor =
    self.bn3.layer.borderColor =
    self.bn4.layer.borderColor =
    self.bn5.layer.borderColor =
    self.bn6.layer.borderColor =
    self.bn7.layer.borderColor =
    self.bn8.layer.borderColor =
    self.bn9.layer.borderColor =
    self.bnStar.layer.borderColor =
    self.bnMesh.layer.borderColor =
    self.viewCallButtons.layer.borderColor =
    self.viewInput.layer.borderColor =
    [[StyleApp borderColor] CGColor];
    
    self.bnAudioCall.layer.cornerRadius =
    self.bnVideoCall.layer.cornerRadius = 5.0f;
}

- (void) keyboardWillBeShown: (NSNotification * ) notification
{
    /* update view to show auto search ant text input only */
    CGSize keyboardSize = [[notification.userInfo objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue].size;
    
    if (!isKeyboardShown) {
        oldBottomViewConstraint = self.bottomViewHeight.constant;
    }
    
    if (keyboardSize.height != 0) {
        self.bottomViewHeight.constant = keyboardSize.height + self.textField.frame.size.height - 20; // 20 to compensate self.tabBarController.tabBar, which is 49px high and covered approximately by half
        
        [self.viewDialButtons setHidden:YES];
        // hide plus button too
        [self.plusLabel setHidden:YES];
    }

    UITapGestureRecognizer * tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDismissKeyboard:)];
    [self.view addGestureRecognizer: tap];
    self.dismissTapRecognizer = tap;
 
    isKeyboardShown = YES;
}

- (void) keyboardWillBeHidden: (NSNotification * ) notification
{
    self.bottomViewHeight.constant = oldBottomViewConstraint;
    [self.viewDialButtons setHidden:NO];
    // show plus button too
    [self.plusLabel setHidden:NO];
    
    [self.view removeGestureRecognizer: self.dismissTapRecognizer];
    
    isKeyboardShown = NO;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void) registerForKeyboardNotifications {
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillBeShown:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillBeHidden:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];
}

- (void) clearLastChar : (id) object {
    NSString * text = self.textField.text;
    if( [text length])
        text = [ text substringToIndex:[text length] - 1];
    [self setTextWithDidChangeEvent: text];
}

- (void) clearTextField : (id) object{
    [self setTextWithDidChangeEvent:@""];
}

- (void) setTextWithDidChangeEvent: (NSString *) text {
    self.textField.text = text;
    [self textFieldDidChange:self.textField];
    
}

- (void) setPlaceholder: (NSString *) placeholder
{
    if ([self.textField respondsToSelector:@selector(setAttributedPlaceholder:)]) {
        UIColor *color = StyleApp.defaultTextColor;
        self.textField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:self.textField.placeholder attributes:@{NSForegroundColorAttributeName: color}];
    }
}

- (void) configureTextField
{
    [self.textField setDelegate:self];
    UIImage * clearButtonImage = [UIImage imageNamed:@"ClearButton"];
    UIButton * clearButton = [[UIButton alloc] initWithFrame:CGRectMake(0.0f, 0.0f, clearButtonImage.size.width+10, clearButtonImage.size.height)];
    [clearButton setImage:clearButtonImage forState:UIControlStateNormal];
    clearButton.contentMode = UIViewContentModeScaleAspectFit;
    [clearButton addTarget:self action:@selector(clearLastChar:) forControlEvents:UIControlEventTouchUpInside];
    
    UILongPressGestureRecognizer * longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    [clearButton addGestureRecognizer:longPress];
    
    
    self.textField.rightView = clearButton;
    self.textField.rightViewMode = UITextFieldViewModeAlways;
    
    [self.textField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    
    
   
    
    
//    CGRect currentFrame = self.bnAudioCall.frame;
//    CGFloat newRightPos = self.bnVideoCall.frame.origin.x + self.bnVideoCall.frame.size.width;
//    currentFrame.size.width = newRightPos - currentFrame.origin.x;
//
//    self.bnAudioCall.frame = currentFrame;
    // [self.bnAudioCall.titleLabel setFont: [UIFont fontWithName:@"HelveticaNeue-Thin" size:24.0f]];
  
   // [self.bnVideoCall setHidden: YES];
    
    self.textField.keyboardType = UIKeyboardTypeURL;
    [self setPlaceholder: NSLocalizedString(@"Input Number", nil)];
    
    
    // FIXME: this is a hack
    // ---------------------
    // init an empty inputAccessoryView to get a reference to the keyboard when it appears
    // i.e., self.inputAccessoryView.superview <-- the keyboard (see notification handler below)
    // otherwise self.inputAccessoryView == nil, thus self.inputAccessoryView.superivew == nil
    // ---------------------
    // Can you fix this? Submit a PR! :)
//    self.textField.inputAccessoryView = [[UIView alloc] init];
}


- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
        oldBottomViewConstraint = 0.0;
        isKeyboardShown = NO;
    }
    return self;
}

- (void) buttonEnable{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(3 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
                       self.bnVideoCall.enabled = YES;
                       self.bnAudioCall.enabled = YES;
                   });
    
}

- (void) onDatabaseUpdate: (NSNotification *) notification
{
    NSError * error;
    [self.fetchedResultsController performFetch: &error];
    [self.searchResults reloadData];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void) showVideoCallButton: (BOOL) showing
{
    if( showing == NO)
    {
        [UIView transitionWithView:self.viewCallButtons
                          duration:0.5
                           options:UIViewAnimationOptionTransitionFlipFromLeft
                        animations:nil
                        completion:^(BOOL finished){
                            CGRect currentFrame = self.bnAudioCall.frame;
                            CGFloat newRightPos = self.bnVideoCall.frame.origin.x + self.bnVideoCall.frame.size.width;
                            currentFrame.size.width = newRightPos - currentFrame.origin.x;
                            
                            self.bnAudioCall.frame = currentFrame;
                            // [self.bnAudioCall.titleLabel setFont: [UIFont fontWithName:@"HelveticaNeue-Thin" size:24.0f]];
                            [self.bnVideoCall setHidden: YES];
                            
                        } ];
    }
    else
    {
        CGRect currentFrame = self.bnAudioCall.frame;
        currentFrame.size.width = self.bnVideoCall.frame.size.width;
        self.bnAudioCall.frame = currentFrame;
       // [self.bnAudioCall.titleLabel setFont: [UIFont fontWithName:@"HelveticaNeue-Thin" size:15.0f]];
       //  [self.bnVideoCall setHidden: NO];
    }
}


- (void) updateTextWithSymbol: (NSString *) symbol{
    if( self.textField.text == nil){
        [self setTextWithDidChangeEvent:symbol];
    }else{
        [self setTextWithDidChangeEvent: [self.textField.text stringByAppendingString:symbol] ];
    }
}

- (IBAction) onLongPress:(UILongPressGestureRecognizer * )sender
{
    if( sender.view == self.bn0)
    {
        if(sender.state == UIGestureRecognizerStateBegan)
            [self updateTextWithSymbol: @"+"];
    }
    if( sender.view == self.textField.rightView)
    {
        if(sender.state == UIGestureRecognizerStateBegan)
            [self clearTextField: sender.view];
    }
}


-(IBAction) onDismissKeyboard:(UITapGestureRecognizer *)sender
{
    CGPoint point = [sender locationInView: sender.view];
    UIView * viewTouched = [sender.view hitTest: point withEvent: nil];
    if( viewTouched != self.viewInput)
    {
        [self.textField resignFirstResponder];
        if (viewTouched.superview != nil && [viewTouched.superview isKindOfClass:[UITableViewCell class]]) {
            // Ignore the warning, nil & type are checked above
            [self tableView:self.searchResults didSelectRowAtIndexPath:[self.searchResults indexPathForCell:viewTouched.superview]];
        }
    }
}

- (IBAction) onClick: (id) sender {
    
    // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    [self.textField resignFirstResponder];
    if( sender == self.bn0 ||
       sender == self.bn1 ||
       sender == self.bn2 ||
       sender == self.bn3 ||
       sender == self.bn4 ||
       sender == self.bn5 ||
       sender == self.bn6 ||
       sender == self.bn7 ||
       sender == self.bn8 ||
       sender == self.bn9 ||
       sender == self.bnStar ||
       sender == self.bnMesh ) {
        NSString * symbol = ((UIButton *)sender).titleLabel.text;
        [self playDtmf:symbol];
        [self updateTextWithSymbol: symbol];
    }
}

//UITextFieldDelegate
- (IBAction)textFieldDidChange:(id)sender
{
    // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    
    self.currentInput = self.textField.text;
    
    NSError * error;
    self.fetchedResultsController.fetchRequest.predicate = [[DBHelper sharedHelper] predicateFilteredNumbers: self.currentInput];
    [self.fetchedResultsController performFetch: &error];
    [self.searchResults reloadData];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField
{
    [self.textField endEditing:YES];
    return YES;
}



//UITableViewDelegate
- (CGFloat) tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    return 0.01f;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return defaultTableRowHeight;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return [self.fetchedResultsController.fetchedObjects count];
}

// Row display. Implementers should *always* try to reuse cells by setting each cell's reuseIdentifier and querying for available reusable cells with dequeueReusableCellWithIdentifier:
// Cell gets various attributes set automatically based on table (separators) and data source (accessory views, editing controls)
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    CommonTableViewCell * cell = [tableView dequeueReusableCellWithIdentifier:kAutoSearchResultCell];
    cell.backgroundColor = StyleApp.navigationColor;
    if(cell)
    {
        Vcard * vcard = (Vcard *)[self.fetchedResultsController.fetchedObjects objectAtIndex:indexPath.row];
        [[HistoryPresenter sharedPresenter] fillHistoryCell:cell withVCard:vcard andSearchString:self.textField.text];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSString * searchString = self.currentInput;
    
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    Vcard * vcard = (Vcard *)[self.fetchedResultsController.fetchedObjects objectAtIndex:indexPath.row];
    NSString * autocomplete = [vcard phoneForSearchString: searchString];
    
    if(autocomplete)
    {
        ParsedUri * parsed = [autocomplete parseUri];
        self.textField.text = [parsed username];
        self.activeVCard = vcard;;
    }
}

-(void) setTextFieldValue:(NSString *)text
{
    textField.text = text;
}


/********************************** send mail  ******************************************************************/
// send code *9999#
- (void) sendMailLog {
    if (![MFMailComposeViewController canSendMail]) {
        DDLogDebug(@"Mail services are not available.");
        return;
    }
    
    
    NSString *dataPath = [NSString stringWithFormat:@"%@/Logs/",NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES)[0]];
    
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"dd-MM-yyyy"];
    NSDate *currentDate = [NSDate date];
    NSString *dateFile = [formatter stringFromDate:currentDate];
    NSString *nameFile = [NSString stringWithFormat:@"%@.zip",dateFile];
    NSString *zipPath = [self tempZipPath:nameFile];
    
    BOOL success = [SSZipArchive createZipFileAtPath:zipPath
                             withContentsOfDirectory:dataPath
                                        withPassword:nil];      //nameFile];
    if (success){
        DDLogInfo(@"Create zip file");
        
        NSData *data = [NSData dataWithContentsOfFile:zipPath];
        if (data) {
            MFMailComposeViewController *emailController = [[MFMailComposeViewController alloc] init];
            emailController.mailComposeDelegate = self;
            [emailController setToRecipients:@[@"hockyapp@svetets.ru"]];
            [emailController setSubject:@"Developer logs"]; // set default subject
            [emailController setMessageBody:[NSString stringWithFormat:@"%@",zipPath] isHTML:NO]; // set Yes if contains html
            [emailController addAttachmentData:data
                                      mimeType:@"application/zip"
                                      fileName:nameFile];
            
            [self presentViewController:emailController animated:YES completion:NULL];
        }
    }else{
        
    }
}

-(void)mailComposeController:(MFMailComposeViewController *)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError *)error{
    switch (result) {
        case MFMailComposeResultSent:
            DDLogDebug(@"E-mail sent successfully.");
            break;
        case MFMailComposeResultSaved:
            DDLogDebug(@"E-mail saved.");
            break;
        case MFMailComposeResultCancelled:
            DDLogDebug(@"E-mail cancelled.");
            break;
        case MFMailComposeResultFailed:
            DDLogDebug(@"E-mail could not be sent.");
            break;
        default:
            break;
    }
    [controller dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark - Private
- (NSString *)tempZipPath:(NSString *)value {
    NSString *path = [NSString stringWithFormat:@"%@/\%@",
                      NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES)[0],value];
    return path;
}

- (NSString *)tempUnzipPath {
    NSString *path = [NSString stringWithFormat:@"%@/\%@",
                      NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES)[0],
                      [NSUUID UUID].UUIDString];
    NSURL *url = [NSURL fileURLWithPath:path];
    NSError *error = nil;
    [[NSFileManager defaultManager] createDirectoryAtURL:url
                             withIntermediateDirectories:YES
                                              attributes:nil
                                                   error:&error];
    if (error) {
        return nil;
    }
    return url.path;
}

- (IBAction)videoCallButtonTap:(UIButton *)sender {
    self.bnVideoCall.enabled = NO;
    self.currentInput = self.textField.text;
    
    NSString *uri =  self.textField.text; //[Tools.shared scannerTel:self.textField.text];
    
    if (self.activeVCard != nil) {
        NumberType* activePhone;
        // check if active phone is equal to the one in textfield
        for (NumberType* phone in [self.activeVCard tels]) {
            if ([uri isEqualToString:phone.uri]) {
                activePhone = phone;
                break;
            }
        }
        
        if (activePhone != nil) {
            if ([self.activeVCard.categories isEqualToString:kMobileContactType]) {
                // we can't use video call for mobile contact
                [[Show share] showAlert:NSLocalizedString(@"The connection doesn't support video call", @"No video call for mobile contact")];
                [self buttonEnable];
                return;
            }
        }
    }
    
    // otherwise
    [[AppDelegate shared].voip makeCall:uri withVideo:YES];

    [self buttonEnable];
}

- (IBAction)audioCallButtonTap:(UIButton *)sender {
    NSUserDefaults *def = [NSUserDefaults standardUserDefaults];

    if ([self.textField.text isEqualToString:@"*9999#"]) {
        [self sendMailLog];
        self.textField.text = @"";
        return;
    }else if([self.textField.text isEqualToString:@"*110382#"]){
        LogsVC *logs = [self.storyboard instantiateViewControllerWithIdentifier:@"LogsVC"];
        TabBarController *tab = (TabBarController *) self.tabBarController;
        UINavigationController *nc = [tab.viewControllers objectAtIndex:HistoryViewControllerIndex];
        [tab tabBarController:tab shouldSelectViewController:nc];
        [nc showViewController:logs sender:self];
        
        self.textField.text = @"";
        return;
    }else if([self.textField.text isEqualToString:@"*11#"]){
        [def setBool:YES forKey:@"isDebug"];
        [def synchronize];
        self.textField.text = @"";

        return;
    }else if([self.textField.text isEqualToString:@"*12#"]){
        [def setBool:NO forKey:@"isDebug"];
        [def synchronize];
        self.textField.text = @"";

        return;
    }
    else if([self.textField.text isEqualToString:@"**110382##"]){
        LogsVC *logs = [self.storyboard instantiateViewControllerWithIdentifier:@"LogsVC"];
        TabBarController *tab = (TabBarController*) self.tabBarController;
        UINavigationController *nc = [tab.viewControllers objectAtIndex:HistoryViewControllerIndex];
        [tab tabBarController:tab shouldSelectViewController:nc];
        [nc showViewController:logs sender:self];
        
        self.textField.text = @"";
        return;
    }else if([self.textField.text isEqualToString:@"*122#"]){
        //  [AppDelegate.shared stopVoip];
        return;
    }else if([self.textField.text isEqualToString:@"*99990#"]){
        self.textField.text = @"";
        return;
    }else if([self.textField.text isEqualToString:@"*99991#"]){
        self.textField.text = @"";
        return;
    }else if([self.textField.text isEqualToString:@"*990#"]){
        [[Sip instance] registerSipAccount:false handler:^(NSError *error) {
            if (error)
                XLog(@"error registerSipAccount");
        }];        self.textField.text = @"";
        return;
    }else if([self.textField.text isEqualToString:@"*991#"]){
        [[Sip instance] registerSipAccount:true handler:^(NSError *error) {
            if (error)
                XLog(@"error registerSipAccount");
        }];
        
        self.textField.text = @"";
        return;
    }
    else if([self.textField.text isEqualToString:@"*65723142#"]) {
        [SettingsManager sharedSettingsManager].useTestPushEnvironment = ![SettingsManager sharedSettingsManager].useTestPushEnvironment;
        [[SettingsManager sharedSettingsManager] saveSettings];
        self.textField.text = @"";
        
        if ([SettingsManager sharedSettingsManager].useTestPushEnvironment) {
            DDLogDebug(@"Push notification url set to test");
        }
        else {
            DDLogDebug(@"Push notification url set to production");
        }
        return;
    }
    
    [self.textField resignFirstResponder];
    
    self.bnAudioCall.enabled = NO;
    self.currentInput = self.textField.text;
    NSString *uri = self.textField.text; //[Tools.shared scannerTel:self.textField.text];
    [[AppDelegate shared].voip makeCall:uri withVideo:NO];
    [self buttonEnable];
}
@end
