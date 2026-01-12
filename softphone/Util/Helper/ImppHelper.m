//
//  ImppHelper.m
//  softphone
//
//  Created by Stas Okunskiy
//  Copyright © 2016 Firma «Svetets LTD». All rights reserved.
//

#import "ImppHelper.h"
#import "AppDelegate.h"


@interface ImppHelper ()

@property (nonatomic, strong) NSSet * imppURIs;
@property (nonatomic, strong) NSArray * onlineContacts;
/* contacts for presence tracking */
@property (nonatomic, strong) NSMutableSet * imppContacts;
@property (nonatomic, strong) NSString * myURI;
@property (nonatomic, strong) NSPredicate * predicateImppDictionary;
@property (nonatomic, strong) NSPredicate * predicateOnlineContacts;
@property (nonatomic, strong) NSString * searchString;
@property (nonatomic, strong) NSArray * filteredOnlineContacts;
@end

@implementation ImppHelper
@synthesize imppContacts;
@synthesize imppURIs;
@synthesize predicateImppDictionary;
@synthesize predicateOnlineContacts;
@synthesize onlineContacts;
@synthesize delegate;
@synthesize filteredOnlineContacts;
@synthesize myURI;

BOOL preventPresenceAlertFlood = NO;
NSTimer* preventPresenceAlertFloodTimer;

#if DEBUG
#define DUMP_PRESENCE 1
#else
#define DUMP_PRESENCE 1
#endif

- (id)init
{
    self = [super init];
    if (self) {
        self.imppURIs = nil;
        self.imppContacts = [NSMutableSet new];
        self.searchString = nil;
        
        self.predicateImppDictionary = [NSPredicate predicateWithFormat:@"%K==$URI", kImppDictionaryUri ];
#if 0
        self.predicateOnlineContacts = [NSPredicate predicateWithFormat:@"!(%K like[c] %@) AND !(%K like[c] %@)", kImppDictionaryPresenceStatus, kPresenceStatusOffline,
                                        kImppDictionaryPresenceStatus, kPresenceStatusUnknown];
#else
        self.predicateOnlineContacts = [NSPredicate predicateWithFormat:@"!(%K like[c] %@)", kImppDictionaryPresenceStatus, kPresenceStatusUnknown ];
#endif
        [self addObserver:self forKeyPath: kImppURIsKeyPath options:NSKeyValueObservingOptionNew|NSKeyValueObservingOptionOld context:(__bridge void *)self];
        [self addObserver:self forKeyPath: kMyURIKeyPath options:NSKeyValueObservingOptionNew|NSKeyValueObservingOptionOld context:(__bridge void *)self];
        [self addObserver:self forKeyPath: kImppContactsKeyPath options:NSKeyValueObservingOptionNew context:(__bridge void *)self];
        [self addObserver:self forKeyPath: kOnlineContactsKeyPath options:NSKeyValueObservingOptionNew context:(__bridge void *)self];
        
        [[NSNotificationCenter defaultCenter] addObserver: self
                                                 selector: @selector(onContactPresenceDidChange:)
                                                     name:kContactPresenceDidChangeNotification
                                                   object:nil];
        
        [[NSNotificationCenter defaultCenter] addObserver: self
                                                 selector: @selector(notificationPresenceStatus:)
                                                     name:kOnPresenceStatus
                                                   object:nil];
        
    }
    return self;
}

- (void) notificationPresenceStatus:(NSNotification *)notif{
    
//    DDLogDebug(@"notificationPresenceStatus: %@", notif.object);
    NSDictionary *dic = notif.object;
    NSString *presence = dic[@"presence"];
    NSString *uri = dic[@"uri"];
    
    if ([presence isEqualToString:kPresenceStatusAboveLimit]) {
        // find impUri for user and remove set it's presence to false
        Vcard* vcard = [[DBManager sharedManager] vcardForUri:uri];
        if (vcard.imppUri) {
            [DBManager.sharedManager setPresence:false  vcard:[vcard objectID]];
            // show alert for user
            @try {
                // Don't spam with alert messages
                if (!preventPresenceAlertFlood) {
                    if (((UITabBarController*)AppDelegate.shared.window.rootViewController).selectedViewController != nil) {
                        UIViewController* currentVC = ((UITabBarController*)AppDelegate.shared.window.rootViewController).selectedViewController;
                        [Tools.shared showAlert:NSLocalizedString(@"The maximum amount of presence status subcriptions is reached", @"The maximum amount of presence status subcriptions is reached") inViewController:currentVC];
                        preventPresenceAlertFlood = YES;
                        
                        if (preventPresenceAlertFloodTimer == nil) {
                            preventPresenceAlertFloodTimer = [NSTimer scheduledTimerWithTimeInterval:30.0
                                                                                              target:self
                                                                                            selector:@selector(preventPresenceAlertFloodDone)
                                                                                            userInfo:nil
                                                                                             repeats:YES];
                        }
                    }
                }
            }
            @catch (NSException* ex) {
                DDLogDebug(@"Alert call crashed in presence status check. Please use Swift instead of Objective C to prevent this.");
            }
        }
    }
    else {
        [self onPresenceStatus:presence forUri:uri];
    }
}

- (void) preventPresenceAlertFloodDone {
    preventPresenceAlertFlood = NO;
    
    [preventPresenceAlertFloodTimer invalidate];
    preventPresenceAlertFloodTimer = nil;
}

- (void)dealloc
{
  [self invalidatePresence];
  [self removeObserver: self forKeyPath: kImppContactsKeyPath];
  [self removeObserver: self forKeyPath: kOnlineContactsKeyPath];
  [self removeObserver: self forKeyPath: kMyURIKeyPath];
  [self removeObserver: self forKeyPath: kImppURIsKeyPath];
  [[NSNotificationCenter defaultCenter] removeObserver: self];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context
{
//   AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
  if (context == (__bridge void *)self) {
    if( [kImppURIsKeyPath isEqualToString:keyPath] )
    {
      [self handleImppChange:change];
    }
    if( [kMyURIKeyPath isEqualToString: keyPath])
    {
      /* get old value */
      NSString * oldImpp = (NSString *)change[NSKeyValueChangeOldKey];
      /* get new value */
      NSString * newImpp = (NSString *)change[NSKeyValueChangeNewKey];
      
      if( [newImpp isEqual: oldImpp ] == NO)
      {
        if( (id)oldImpp != [NSNull null] ){
#if DUMP_PRESENCE
          DDLogDebug(@"Unsubscribe my presence uri: %@", oldImpp);
#endif
          NSDictionary * dict = @{ kImppDictionaryUri : oldImpp,
                                kImppDictionarySubscribtionFlag : @(NO)
                                };
        [[Sip instance] delPresenceWatching: dict];
        }
        if( (id)newImpp != [NSNull null] &&
            [self.imppURIs containsObject: newImpp] == NO)
        {
#if DUMP_PRESENCE
          DDLogDebug(@"Subscribe my presence uri: %@", newImpp);
#endif
          NSDictionary * d = @{ kImppDictionaryUri : newImpp,
                                kImppDictionarySubscribtionFlag : @(YES)
                                };
          [[Sip instance] addPresenceWatching: d];
        }
      }
      else
      {
        NSDictionary * dict = @{ kImppDictionaryUri : newImpp,
                              kImppDictionarySubscribtionFlag : @(YES)
                              };
        [[Sip instance] setPresenceWatching:dict];
      }
    }
    if( [kImppContactsKeyPath isEqualToString: keyPath])
    {
      if([self.delegate respondsToSelector:@selector(imppHelper:didChangeContacts:)])
      {
        [self.delegate imppHelper: self didChangeContacts: self.imppContacts ];
      }
      [[NSNotificationCenter defaultCenter] postNotificationName: kNotificationImppContactsChanged object: self.imppContacts];
      self.onlineContacts = [self updateOnlineContacts];
      
    }
    if( [kOnlineContactsKeyPath isEqualToString: keyPath])
    {
      [self filterWithSearchString: self.searchString];
      if([self.delegate respondsToSelector:@selector(imppHelper:didChangeOnlineContacts:)])
      {
        [self.delegate imppHelper: self didChangeOnlineContacts: self.onlineContacts ];
      }
      [[NSNotificationCenter defaultCenter] postNotificationName: kNotificationOnlineContactsChanged object: self.onlineContacts];
    }
  } else {
    [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
  }
}

- (void) onContactPresenceDidChange: (NSNotification *) n
{
    // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
    Vcard * vcard = (Vcard *) [DBManager.sharedManager objectWithID: n.object];
    if( vcard )
    {
        if (vcard.imppUri) {
            if( [vcard.presence boolValue]) {
                [self subscribe: vcard.imppUri];
            }
            else {
                [self unsubscribe: vcard.imppUri];
            }
        }
    }
}

- (void) handleImppChange: (NSDictionary *)change
{
  /* get old value */
  NSSet * oldImpp = (NSSet *)change[NSKeyValueChangeOldKey];
  /* get new value */
  NSSet * newImpp = (NSSet *)change[NSKeyValueChangeNewKey];
  
#if 1
  if( (NSNull *)newImpp != [NSNull null])
  {
    NSMutableSet * intersection = [NSMutableSet new];
    /* refresh matching */
    if( (NSNull *)oldImpp != [NSNull null])
    {
      intersection = [NSMutableSet setWithSet:newImpp];
      [intersection intersectSet: oldImpp];
      
      /* unsubscribe non-matching from old */
      NSMutableSet * obsolete = [NSMutableSet setWithSet: oldImpp];
      [obsolete minusSet: intersection];
      for( NSString * uri in obsolete)
      {
#if DUMP_PRESENCE
        DDLogDebug(@"Unsubscribe presence uri: %@", uri);
#endif
        [self unsubscribe: uri];
      }
    }
    
    /* subscribe unmatching from new */
    NSMutableSet * pending = [NSMutableSet setWithSet: newImpp];
    [pending minusSet: intersection];
    for( NSString * uri in pending)
    {
#if DUMP_PRESENCE
      DDLogDebug(@"Subscribe presence uri: %@", uri);
#endif
      [self subscribe: uri];
    }
    
/*
    for( NSString * uri in intersection)
    {
#if DUMP_PRESENCE
      DDLogDebug(@"Refresh presence uri: %@", uri);
#endif
      [self refresh: uri];
    }
*/
  }
  else if ((NSNull *)oldImpp != [NSNull null] )
  {
    /* unsubscribe all from old */
    for( NSString * uri in oldImpp)
    {
#if DUMP_PRESENCE
      DDLogDebug(@"Unsubscribe presence uri: %@", uri);
#endif
      [self unsubscribe: uri];
    }
  }
#else
  if ((NSNull *)oldImpp != [NSNull null] )
  {
    for( NSString * uri in oldImpp)
      [self unsubscribe: uri];
  }
  if( (NSNull *)newImpp != [NSNull null])
  {
    for( NSString * uri in newImpp)
      [self subscribe: uri];
  }
  
#endif
}

- (void) refreshSubscribtion
{
  for( NSString * uri in self.imppURIs)
  {
    [self refresh: uri];
  }
}

- (void) destroySubscribtion
{
  self.myURI = nil;
  self.imppURIs = nil;  
}

- (void) createSubscribtion
{  
    NSString * login = (NSString *)[SettingsManager.sharedSettingsManager AccountSipLogin ];
    NSString * domain = (NSString *)[SettingsManager.sharedSettingsManager AccountSipDomain];
    if( [login length] && [domain length])
    {
        self.myURI = [NSString stringWithFormat:@"sip:%@@%@", login, domain ];
    }
    else
        self.myURI = nil;
    
    self.imppURIs = [DBManager.sharedManager imppURIs];
}

- (NSDictionary *) imppDictionaryForUri: (NSString *) uri
{
    if (uri) {
        NSPredicate * predicate = [self.predicateImppDictionary predicateWithSubstitutionVariables:@{@"URI":uri} ];
        NSSet * orderedSet = [self.imppContacts filteredSetUsingPredicate:predicate];
        return (NSDictionary *)[orderedSet anyObject];
    }
    return nil;
}

- (void) subscribe: (NSString *) uri
{
  //AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
  NSDictionary * dict = [self imppDictionaryForUri: uri];
  if( dict == nil )
  {
    NSMutableDictionary * d = [NSMutableDictionary dictionaryWithDictionary:
                                                  @{ kImppDictionaryUri : uri,
                                                     kImppDictionarySubscribtionFlag : @(YES),
                                                     kImppDictionaryPresenceStatus: kPresenceStatusUnknown
                                                   }];

    IndividualType * vcard = [DBManager.sharedManager individualForImpp: uri];
    if( vcard )
    {
      [d setObject: vcard.fullName forKey:kImppDictionaryContactName];
    }
    [self.imppContacts addObject: d];
    [[Sip instance] addPresenceWatching: d];
  }
  else
  {
    [self refreshWithDictionary: dict];
  }
  
}

- (BOOL) onlineStatusForUri: (NSString *) uri
{
  NSString * status = [self presenceStatusForUri: uri];
  if( !status)
      return NO;
    
//  else if ( NSOrderedSame != [status caseInsensitiveCompare: kPresenceStatusUnknown ] /*&&
//            NSOrderedSame != [status caseInsensitiveCompare: kPresenceStatusOffline ]*/ )
//  {
//    return YES;
//  }
  else
    return YES;
}

- (NSString *) presenceStatusForUri: (NSString *) uri
{
  if( uri )
  {
    NSDictionary * dict = [self imppDictionaryForUri: uri];
    return [dict objectForKey: kImppDictionaryPresenceStatus];
  }
  return nil;
}

- (UIImage *) presenceImageForUri: (NSString *) uri
{
    NSString * status = [self presenceStatusForUri: uri];
    UIImage * img = nil;
    if(NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusUnknown]) {
        img = [UIImage imageNamed:@"StatusOffline"]; // was nil here
        
        return img;
    }
    
    if( NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusOffline]){
        img = [UIImage imageNamed:@"StatusOffline"];
        
        return img;
    }
    
    if (NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusOnline]) {
        img = [UIImage imageNamed:@"StatusOnline"];
        
        return img;
    }
    
    if( NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusBusy])
    {
        img = [UIImage imageNamed:@"StatusDnd"];
    }
    else if( NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusTalking] ||
            NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusAlerting])
    {
        img = [UIImage imageNamed:@"StatusTalking"];
    }
    return img;
}

- (void) unsubscribe: (NSString *) uri
{
  //AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
  NSDictionary * dict = [self imppDictionaryForUri: uri];
  if( dict )
  {
   [[Sip instance] delPresenceWatching: dict];
    [self.imppContacts removeObject: dict];
    self.onlineContacts = [self updateOnlineContacts];
    
    NSMutableDictionary * removedDict = [NSMutableDictionary dictionaryWithDictionary:dict];
    [removedDict setObject:@(NO) forKey:kImppDictionarySubscribtionFlag];
  }
}

- (void) refreshWithDictionary: (NSDictionary *) dict
{
  // AppDelegate * appDelegate = (AppDelegate *)[[UIApplication sharedApplication] delegate];
  if( dict )
  {
    [[Sip instance] setPresenceWatching: dict];
  }
}

- (void) refresh: (NSString *) uri
{
  NSDictionary * dict = [self imppDictionaryForUri: uri];
  if( dict )
    [self refreshWithDictionary: dict];
}

- (void) onPresenceStatus: (NSString *) presenceStatus forUri: (NSString *) uri
{
#if DUMP_PRESENCE
  DDLogDebug(@"Presence: %@ is %@", uri, presenceStatus);
#endif
  NSDictionary * dict = [self imppDictionaryForUri: uri];
  if( dict )
  {
    if( [presenceStatus isEqualToString: dict[ kImppDictionaryPresenceStatus ]] == NO )
    {
      NSMutableDictionary * updatedDict = [NSMutableDictionary dictionaryWithDictionary: dict];
      [updatedDict setValue: presenceStatus forKey: kImppDictionaryPresenceStatus];
      [self.imppContacts removeObject: dict];
      [self.imppContacts addObject: updatedDict];
      if([self.delegate respondsToSelector:@selector(imppHelper:didChangeStatus:)])
      {
        [self.delegate imppHelper: self didChangeStatus: updatedDict ];
      }
      [[NSNotificationCenter defaultCenter] postNotificationName:kNotificationPresenceStatusChanged object: (NSDictionary *)updatedDict];
    }
  }
  self.onlineContacts = [self updateOnlineContacts];
}


/* resets all statuses to unknown */
- (void) invalidatePresence
{
  for( NSDictionary * imppDict in self.onlineContacts )
  {
    if( [self.myURI isEqualToString:imppDict[kImppDictionaryUri] ] == NO)
    [self onPresenceStatus:kPresenceStatusOffline/* kPresenceStatusUnknown */ forUri: imppDict[kImppDictionaryUri] ];
  }
}

- (NSSet *) contacts
{
  return imppContacts;
}

- (NSArray *) updateOnlineContacts
{
#if 1
  NSMutableSet * online = [NSMutableSet new];
  for( NSDictionary * pres in self.imppContacts )
  {
    NSString * status = pres[kImppDictionaryPresenceStatus];
  //  if( /*NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusOffline ] ||*/
   //     NSOrderedSame == [status caseInsensitiveCompare: kPresenceStatusUnknown ] )
   //   continue;    
    [online addObject: pres];
  }
#else
  NSSet * online = [self.imppContacts filteredSetUsingPredicate: self.predicateOnlineContacts];
#endif
  NSSortDescriptor * nameSort = [NSSortDescriptor sortDescriptorWithKey: kImppDictionaryContactName ascending: YES];
  NSSortDescriptor * statusSort = [NSSortDescriptor sortDescriptorWithKey: kImppDictionaryPresenceStatus
                                                                ascending: YES
                                                               comparator:
                                                               ^NSComparisonResult(NSString * _Nonnull obj1, NSString *  _Nonnull obj2)
                                                               {
                                                                 if( [obj1 isEqualToString: obj2])
                                                                   return NSOrderedSame;
                                                                 else if( [obj1 isEqualToString: kPresenceStatusOffline])
                                                                   return NSOrderedDescending;
                                                                 else
                                                                   return NSOrderedAscending;
                                                               }];
  
  return  [[online allObjects] sortedArrayUsingDescriptors:@[ statusSort, nameSort ]];
}

- (void) filterWithSearchString: (NSString *) searchText
{
  self.searchString = searchText;
  NSPredicate * predicate = [NSPredicate predicateWithFormat: @"(%K CONTAINS[cd] %@) OR (%K CONTAINS[cd] %@)",
                             kImppDictionaryContactName, searchText,
                             kImppDictionaryUri, searchText];
  self.filteredOnlineContacts = [self.onlineContacts filteredArrayUsingPredicate: predicate];
}

@end
