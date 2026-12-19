#import "MenuBarBridge.h"
#import <dlfcn.h>
#import <objc/message.h>

static NSString *const GVTFramework = @"/System/Library/PrivateFrameworks/MenuBarClientCore.framework/MenuBarClientCore";

static SEL GVTInit(void) { return NSSelectorFromString(@"initWithAllowedSystemItems:allowedBundleIdentifiers:"); }
static SEL GVTActivate(void) { return NSSelectorFromString(@"activateWithConfiguration:completionHandler:"); }
static SEL GVTInvalidate(void) { return NSSelectorFromString(@"invalidate"); }
static Class GVTConfiguration(void) { return NSClassFromString(@"MBAssessmentModeConfiguration"); }
static Class GVTAssertion(void) { return NSClassFromString(@"MBAssessmentModeAssertion"); }

static NSError *GVTError(NSString *reason) {
    return [NSError errorWithDomain:@"GVTVisibility" code:1 userInfo:@{NSLocalizedDescriptionKey: reason}];
}

BOOL GVTVisibilityIsAvailable(void) {
    if (!dlopen(GVTFramework.fileSystemRepresentation, RTLD_NOW | RTLD_LOCAL)) {
        return NO;
    }
    return GVTConfiguration() && GVTAssertion()
        && [GVTConfiguration() instancesRespondToSelector:GVTInit()]
        && [GVTAssertion() instancesRespondToSelector:GVTActivate()]
        && [GVTAssertion() instancesRespondToSelector:GVTInvalidate()];
}

void GVTVisibilityActivate(NSArray<NSNumber *> *systemItems,
                           NSArray<NSString *> *bundleIdentifiers,
                           void (^completion)(id, NSError *)) {
    void (^finish)(id, NSError *) = ^(id assertion, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{ completion(assertion, error); });
    };
    if (!GVTVisibilityIsAvailable()) {
        finish(nil, GVTError(@"MenuBarClientCore indisponível"));
        return;
    }
    @try {
        // As duas listas precisam ser NSArray: o framework acessa por índice.
        id configuration = ((id (*)(id, SEL, NSArray *, NSArray *))objc_msgSend)(
            [GVTConfiguration() alloc], GVTInit(), [systemItems copy], [bundleIdentifiers copy]);
        id assertion = [[GVTAssertion() alloc] init];
        if (!configuration || !assertion) {
            finish(nil, GVTError(@"Configuração não criada"));
            return;
        }
        ((void (*)(id, SEL, id, void (^)(NSError *)))objc_msgSend)(
            assertion, GVTActivate(), configuration, ^(NSError *error) {
                finish(error ? nil : assertion, error);
            });
    } @catch (NSException *exception) {
        finish(nil, GVTError(exception.reason ?: exception.name));
    }
}

void GVTVisibilityInvalidate(id assertion) {
    @try {
        if ([assertion respondsToSelector:GVTInvalidate()]) {
            ((void (*)(id, SEL))objc_msgSend)(assertion, GVTInvalidate());
        }
    } @catch (NSException *exception) {
        NSLog(@"GVTVisibility: invalidate falhou: %@", exception.name);
    }
}
