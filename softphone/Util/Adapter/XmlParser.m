#import "XmlParser.h"

@implementation XmlParser

@synthesize parser;
@synthesize xmlData = _xmlData, dictionary = _dictionary, currentNode = _currentNode, currentParentNode = _currentParentNode;
NSString* element = @"";
BOOL hasException = false;

NSMutableArray<VcardModel*>* vCards;
VcardModel* vCard;
NumberTypeModel* activeNumber;

- (NSMutableArray<VcardModel*>*)parseXMLWithContent:(NSString *)content {
    
    if (parser == nil) {
        parser = [[NSXMLParser alloc] initWithData:[content dataUsingEncoding:NSUTF8StringEncoding]];
        [parser setDelegate:self];
    }
    
    [parser parse];
    
    if (!hasException) {
        return vCards;
    }
    else {
        return nil;
    }
    
    return nil;
}

- (NSMutableArray<VcardModel*>*)parseXMLWithData: (NSData*) data {
    @try {
        if (parser == nil) {
            parser = [[NSXMLParser alloc] initWithData:data];
            [parser setDelegate:self];
        }
        
        [parser parse];
        
        if (!hasException) {
            return vCards;
        }
        else {
            return nil;
        }
        
        return nil;
    }
    @catch(NSException* ex) {
        DDLogDebug(@"Exception in xml parser: %@", ex.reason);
    }
}

- (id)initWithXMLData:(NSData *)xmlData
{
    hasException = false;
    if(self = [super init]){
        _xmlData = xmlData;
    }
    return self;
}

- (NSMutableDictionary *)dictionary
{
    if(!_dictionary){
        _dictionary = [[NSMutableDictionary alloc] init];
        
        NSXMLParser *parser = [[NSXMLParser alloc] initWithData:self.xmlData];
        parser.delegate = self;
        [parser parse];
        
    }
    return _dictionary;
}

- (NSMutableDictionary *)currentNode
{
    if(!_currentNode){
        _currentNode = _dictionary;
    }
    return _currentNode;
}

- (void)parser:(NSXMLParser *)parser didStartElement:(NSString *)elementName namespaceURI:(NSString *)namespaceURI qualifiedName:(NSString *)qName attributes:(NSDictionary *)attributeDict
{
    NSMutableDictionary *node = [[NSMutableDictionary alloc] init];
    
    [self.currentNode setObject:node forKey:elementName];
    self.currentParentNode = self.currentNode;
    self.currentNode = node;
    
    if([attributeDict count] != 0)
    {
        [self.currentNode setObject:attributeDict forKey:@"attributes"];
    }
    
    if ([elementName isEqualToString:@"vcards"]) {
        vCards = [[NSMutableArray<VcardModel*> alloc] init];
    }
    else if ([elementName isEqualToString:@"vcard"]) {
        vCard = [[VcardModel alloc] init];
    }
    else if ([elementName isEqualToString:@"tel"]) {
        activeNumber = [[NumberTypeModel alloc] init];
    }
    
//    NSLog(@"Started Element %@", elementName);
}

- (void)parser:(NSXMLParser *)parser didEndElement:(NSString *)elementName namespaceURI:(NSString *)namespaceURI qualifiedName:(NSString *)qName
{
    self.currentNode = self.currentParentNode;
//    NSLog(@"Found an element named: %@ with a value of: %@", elementName, element);
    
    if ([elementName isEqualToString: @"Message"]) { // change to const keys
        if (![element isEqualToString: @"Success"]) {
            hasException = true;
            return;
        }
    }
    else if ([elementName isEqualToString:@"vcard"]) {
        if (vCard != nil) {
            [vCards addObject:vCard];
        }
    }
    else if ([elementName isEqualToString:@"kind"]) {
        vCard.kind = element;
    }
    else if ([elementName isEqualToString:@"fn"]) {
        vCard.fullName = element;
    }
    else if ([elementName isEqualToString:@"uid"]) {
        vCard.uid = element;
    }
    // for groups only
    else if ([elementName isEqualToString:@"uuid"]) {
        if ([vCard.kind isEqualToString:kVcardKindGroup]) {
//            vCard.uid = element;
        }
    }
    else if ([elementName isEqualToString:@"categories"]) {
        vCard.categories = element;
    }
    else if ([elementName isEqualToString:@"tel"]) {
        // check this!
        if (vCard.telNumbers == nil) {
            vCard.telNumbers = [[NSMutableArray<NumberTypeModel*> alloc] init];
        }
        activeNumber.uri = element;
        [vCard.telNumbers addObject:activeNumber];
    }
    // Other tel stuff goes here
    // Presume that we have an initialized number here
    else if ([elementName isEqualToString:@"pref"]) {
        if (activeNumber == nil) {
            activeNumber = [[NumberTypeModel alloc] init];
        }
        // ???
        //        currentNumber. = element;
    }
    else if ([elementName isEqualToString:@"type"]) {
        if (activeNumber == nil) {
            activeNumber = [[NumberTypeModel alloc] init];
        }
        // check this
        // Check for existing type priority
        if( [element isEqualToString: @"video"] || [activeNumber.type isEqualToString: kPhoneTypeSip])
            activeNumber.type = kPhoneTypeSip;
        else
            if( [element isEqualToString: @"home"] || [activeNumber.type isEqualToString: kPhoneTypeHome])
                activeNumber.type = kPhoneTypeHome;
            else
                if( [element isEqualToString: @"work"] || [activeNumber.type isEqualToString: kPhoneTypeWork])
                    activeNumber.type = kPhoneTypeWork;
                else
                    if( [element isEqualToString: @"cell"] || [activeNumber.type isEqualToString: kPhoneTypeCell])
                        activeNumber.type = kPhoneTypeCell;
                    else
                        if( [element isEqualToString: @"inner"] || [activeNumber.type isEqualToString: kPhoneTypeInner])
                            activeNumber.type = kPhoneTypeInner;
                        else
                            if( [element isEqualToString: @"fax"] || [activeNumber.type isEqualToString: kPhoneTypeFax])
                                activeNumber.type = kPhoneTypeFax;
                            else
                                if( [element isEqualToString: @"voice"] || [activeNumber.type isEqualToString: kPhoneTypeVoice])
                                    activeNumber.type = kPhoneTypeVoice;
                                else
                                    if( [element isEqualToString: @"text"] || [activeNumber.type isEqualToString: @"text"])
                                        activeNumber.type = @"text";
        
    }
    else if ([elementName isEqualToString:@"impp"]) {
        vCard.imppUri = element;
    }
    else if ([elementName isEqualToString:@"email"]) {
        vCard.email = element;
    }
    else if ([elementName isEqualToString:@"member"]) {
        if (vCard.participants == nil) {
            vCard.participants = [[NSMutableArray<NSString*> alloc] init];
        }
        [vCard.participants addObject:element];
    }
}

- (void)parser:(NSXMLParser *)parser foundCharacters:(NSString *)string
{
    NSString *trimmedString = [string stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    
    if([trimmedString length] != 0){
        [self.currentNode setObject:trimmedString forKey:@"value"];
        element = trimmedString;
    }
    else {
        element = @"";
    }
}

@end
