//
//  ObjectManager.h
//  OrayTalk
//
//  Created by Ping Zhang on 16/05/2017.
//  Copyright © 2017 Ping Zhang. All rights reserved.
//

#import <Foundation/Foundation.h>

//public typealias ObjectManagerPredicate<TObject: Equatable> = (TObject) -> (Bool)

typedef BOOL (^ObjectManagerPredicate)(id);
@interface ObjectManager<__covariant KeyType, __covariant ObjectType>: NSObject
{
    NSArray<ObjectType>* _readonlyCopy;
}

@property(nonatomic, readonly)NSInteger count;
-(void)addObject:(__kindof ObjectType)obj byKey:(KeyType)key;

-(void)clear;
-(BOOL)contains:(KeyType)key;
-(__kindof ObjectType)get:(KeyType)key;
-(NSArray<__kindof ObjectType> *)getAll;
-(NSArray<__kindof ObjectType> *)searchByPredicate:(NSPredicate*)predicate;
//
// Summary:
//     返回的列表不能被修改。【使用缓存】
-(NSArray<__kindof ObjectType> *)getAllReadonly;
-(NSArray<KeyType> *)getKeyList;
-(NSArray<KeyType> *)getKeyListByObj:(__kindof ObjectType)obj;
-(void)remove:(KeyType)key;
-(void)removeByPredicate:(ObjectManagerPredicate)predicate;
//根据object的条件来删除
-(void)removeByPredication:(NSPredicate *)prediacte;
-(void)removeByValue:(__kindof ObjectType)objValue;
-(NSDictionary<KeyType, __kindof ObjectType> *)toDictionary;
@end
