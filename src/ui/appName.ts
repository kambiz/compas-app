import { Platform } from 'react-native';

/**
 * The iOS app is published as "Baton"; Android keeps "Compás Remote".
 * Translations spell the old name several ways, so swap any of them on iOS.
 */
export const APP_NAME = Platform.OS === 'ios' ? 'Baton' : 'Compás Remote';

const TRANSLATED_NAMES = /Comp[aá]s[\s-]?(?:Remote|Remoto|kaukosäädin|afstandsbediening|リモート|遥控器)/g;

export function withAppName(text: string): string {
  return Platform.OS === 'ios' ? text.replace(TRANSLATED_NAMES, APP_NAME) : text;
}
