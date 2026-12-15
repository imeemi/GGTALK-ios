//
//  OrganizationBag.h
//  OrayTalk
//
//  Created by Ping Zhang on 09/02/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface OrganizationBag<__covariant TOrg> : NSObject<NSCoding>
{
    NSMutableArray<TOrg>* _itemList;
    int _version;
    id typeSample;
}
-(id)init;
-(id)initWithList:(NSArray<TOrg>*) list withVersion:(int)ver;
@property(nonatomic, strong)NSArray<TOrg> *itemList;
@property(nonatomic)int version;

@end
