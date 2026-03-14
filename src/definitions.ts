export interface MultiScreenRecorderPlugin {
  echo(options: { value: string }): Promise<{ value: string }>;
  startRecording(options?: RecordingOptions): Promise<void>;
  stopRecording(): Promise<RecordingResult>;
  onResult(callback: (result: RecordingResult) => void): Promise<void>;
  getStatus(): Promise<RecordingStatus>;
}

export interface RecordingOptions {
  quality?: 'low' | 'medium' | 'high';
  audiEnabled?: boolean;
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
