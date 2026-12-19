// Única fronteira com o framework privado MenuBarClientCore do macOS 27.
// Adaptado do Hidden Bar (MIT), ver NOTICE.md.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Se o framework, as classes e os seletores usados existem neste macOS.
BOOL GVTVisibilityIsAvailable(void);

/// Deixa visíveis só os itens do sistema e apps informados. O macOS devolve tudo
/// quando a restrição é invalidada ou o processo termina.
void GVTVisibilityActivate(NSArray<NSNumber *> *systemItems,
                           NSArray<NSString *> *bundleIdentifiers,
                           void (NS_SWIFT_UI_ACTOR ^completion)(id _Nullable assertion, NSError * _Nullable error));

void GVTVisibilityInvalidate(id assertion);

NS_ASSUME_NONNULL_END
