import { WebPlugin } from '@capacitor/core';

import type { MultiScreenRecorderPlugin, RecordingOptions, RecordingResult, RecordingStatus } from './definitions';

export class MultiScreenRecorderWeb extends WebPlugin implements MultiScreenRecorderPlugin {
  async echo(options: { value: string }): Promise<{ value: string }> {
    console.log('ECHO', options);
    return options;
  }

  async startRecording(_options?: RecordingOptions): Promise<void> {
    throw new Error('Method not implemented.');
  }

  async stopRecording(): Promise<RecordingResult> {
    throw new Error('Method not implemented.');
  }

  async onResult(_callback: (result: RecordingResult) => void): Promise<void> {
    throw new Error('Method not implemented.');
  }

  async getStatus(): Promise<RecordingStatus> {
    throw new Error('Method not implemented.');
  }
}
