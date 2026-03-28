export interface MultiScreenRecorderPlugin {
  echo(options: { value: string }): Promise<{ value: string }>;
  startRecording(options?: RecordingOptions): Promise<void>;
  stopRecording(): Promise<RecordingResult>;
  getStatus(): Promise<RecordingStatus>;
  setOutputPath(options: { path: string }): Promise<void>;
}

export interface RecordingOptions {
  path?: string;
  quality?: 'low' | 'medium' | 'high';
  audioEnabled?: boolean;
}

export interface RecordingResult {
  filePath: string;
  duration: number;
  size: number;
}

export interface RecordingStatus {
  isRecording: boolean;
  duration?: number;
}
