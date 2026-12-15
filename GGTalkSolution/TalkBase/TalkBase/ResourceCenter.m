//
//  ResourceCenter.m
//
//  Created by Ping Zhang on 22/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <TalkBase/ClientOutter.h>
#import <TalkBase/TalkBase-Swift.h>
@implementation ResourceCenter
@synthesize userFunctionState;
@synthesize clientOutter = _clientOutter;
@synthesize rapidPassiveEngine = _rapidEngine;
@synthesize talkBaseInfoTypes = _talkBaseInfoTypes;
@synthesize localChatRecordPersister = _localChatRecordPersister;
@synthesize remoteChatRecordGetter = _remoteChatRecordGetter;
@synthesize clientGlobalCache = _clientGlobalCache;
@synthesize taskBaseHandler = _clientHandler;
@synthesize unitInfoProvider = _unitInfoProvider;
@synthesize talkBaseHelper = _talkBaseHelper;
@synthesize chatViewController = _chatViewController;
@synthesize recentListViewControllerNotify = _recentListViewControllerNotify;

+(void)orayUIAppearance:(BOOL)defaultStyle {
    if (defaultStyle) {
        UIBarButtonItem.appearance.tintColor = UIColor.whiteColor;
        NSDictionary* attributes = @{
                                     NSFontAttributeName: [UIFont systemFontOfSize:0.1],
                                     NSForegroundColorAttributeName: UIColor.clearColor
                                     };
        [UIBarButtonItem.appearance setTitleTextAttributes:attributes forState:UIControlStateNormal];
        [UIBarButtonItem.appearance setTitleTextAttributes:attributes forState:UIControlStateHighlighted];
        
    }
    else {
        UIBarButtonItem.appearance.tintColor = UIColor.blackColor;
        NSDictionary* attributes = @{
                                     NSFontAttributeName: [UIFont systemFontOfSize:18],
                                     NSForegroundColorAttributeName: UIColor.blackColor
                                     };
        [UIBarButtonItem.appearance setTitleTextAttributes:attributes forState:UIControlStateNormal];
        [UIBarButtonItem.appearance setTitleTextAttributes:attributes forState:UIControlStateHighlighted];

        
        

    }
}
-(id)init
{
    if(self = [super init])
    {
       
    }
    
    return self;
}

-(BOOL)connected
{
    return _rapidEngine.connected;
}
-(NSString *)currentUserID
{
    return _rapidEngine.currentUserID;
}

-(void)initialize:(RapidPassiveEngine *)engine withHelper:(NSObject<ITalkBaseHelper>*)helper withTypes:(TalkBaseInfoTypes *)types unitInfoProvider:(NSObject<IOrayUnitInfoProvider>*)provider chatRecordGetter:(NSObject<IChatRecordGetter>*)remote listViewNotify:(RecentListViewControllerNotify*)notify viewController:(NSObject<IChatFormViewController>*)controller callback:(void (^)())callback
{
    
    _rapidEngine = engine;
    _talkBaseInfoTypes = types;
    _unitInfoProvider = provider;
    _remoteChatRecordGetter = remote;
    if(!_localChatRecordPersister) {
        _localChatRecordPersister = [[ChatRecordPersister alloc]init];
    }
    _clientGlobalCache = [[ClientGlobalCache alloc]initWithEngine:engine withTalkHelper:helper withInfoType:types];
    _clientOutter = [[ClientOutter alloc]initWithEngine:_rapidEngine witchCache:_clientGlobalCache recordPersister:_localChatRecordPersister infoType:_talkBaseInfoTypes talkHelper:helper];
    
    if(!_clientHandler)
        _clientHandler = [[ClientHandler alloc]initUsingCenter:self withListNofity:notify];
    _talkBaseHelper = helper;
    _chatViewController = controller;
    _recentListViewControllerNotify = notify;
    userFunctionState = UserFunctionStateNormal;
    
    if (callback != nil) {
        callback();
    }
}

- (NSArray *)searchGroup:(NSString *)idOrName {
    NSMutableArray* result = [NSMutableArray new];
    
    NSArray* cachedResult = [_clientGlobalCache searchGroupInCache:idOrName];
    [result addObjectsFromArray:cachedResult];
    
    NSArray* groupResultFromNetwork = [_clientOutter findGroup:idOrName];
    if(groupResultFromNetwork.count > 0) {
        for (id<IOrayGroup> group in groupResultFromNetwork) {
            NSPredicate* tmpPredicate = [NSPredicate predicateWithFormat:@"%K == %@", IOrayUnitConstants.FIELD_NAME_ID, group.ID];
            NSArray* matched = [result filteredArrayUsingPredicate:tmpPredicate];
            
            if(matched.count == 0) {
                [result addObject:group];
            }
        }
    }
    
    return result;
    
}

- (NSArray *)searchUser:(NSString *)idOrName {
    NSMutableArray* result = [NSMutableArray new];
    NSArray* cachedResult = [_clientGlobalCache searchUserInCache:idOrName];
    
    [result addObjectsFromArray:cachedResult];
    NSArray* networkResult = [_clientOutter findUser:idOrName];
    
    
    if (networkResult.count > 0) {
        for (id<IOrayUser> it in networkResult) {
            NSPredicate* tmpPredicate = [NSPredicate predicateWithFormat:@"%K == %@", IOrayUnitConstants.FIELD_NAME_ID, it.ID];
            NSArray* matched = [result filteredArrayUsingPredicate:tmpPredicate];
            if(matched.count == 0) {
                [result addObject:it];
            }
        }
    }
    
    return result;
}
@end
