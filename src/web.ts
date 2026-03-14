import { WebPlugin } from '@capacitor/core';

import type { MultiScreenRecorderPlugin } from './definitions';

export class MultiScreenRecorderWeb extends WebPlugin implements MultiScreenRecorderPlugin {
  async echo(options: { value: string }): Promise<{ value: string }> {
    console.log('ECHO', options);
    return options;
  }
}
