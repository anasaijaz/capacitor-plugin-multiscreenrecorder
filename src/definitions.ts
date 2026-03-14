export interface MultiScreenRecorderPlugin {
  echo(options: { value: string }): Promise<{ value: string }>;
}
