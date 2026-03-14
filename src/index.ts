import { registerPlugin } from '@capacitor/core';

import type { MultiScreenRecorderPlugin } from './definitions';

const MultiScreenRecorder = registerPlugin<MultiScreenRecorderPlugin>('MultiScreenRecorder', {
  web: () => import('./web').then((m) => new m.MultiScreenRecorderWeb()),
});

export * from './definitions';
export { MultiScreenRecorder };
