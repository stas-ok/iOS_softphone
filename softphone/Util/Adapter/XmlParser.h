#import <Foundation/Foundation.h>
#import "VcardModel.h"
#import "NumberTypeModel.h"

@interface XmlParser : NSObject <NSXMLParserDelegate>

@property (strong) NSXMLParser* parser;
@property (strong, nonatomic) NSData *xmlData;
@property (strong, nonatomic) NSMutableDictionary *dictionary;
@property (strong, nonatomic) NSMutableDictionary *currentNode;
@property (strong, nonatomic) NSMutableDictionary *currentParentNode;

- (id)initWithXMLData:(NSData *)xmlData;

- (NSMutableDictionary *)dictionary;

- (NSMutableArray<VcardModel*>*) parseXMLWithContent: (NSString*) location;
- (NSMutableArray<VcardModel*>*) parseXMLWithData: (NSData*) data;

@end
