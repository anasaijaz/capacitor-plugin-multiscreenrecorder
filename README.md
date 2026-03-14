# capacitor-plugin-multiscreenrecorder

This plugin enables users to screen record own and other apps

## Install

To use npm

```bash
npm install capacitor-plugin-multiscreenrecorder
````

To use yarn

```bash
yarn add capacitor-plugin-multiscreenrecorder
```

Sync native files

```bash
npx cap sync
```

## API

<docgen-index>

* [`echo(...)`](#echo)
* [`startRecording(...)`](#startrecording)
* [`stopRecording()`](#stoprecording)
* [`onResult(...)`](#onresult)
* [`getStatus()`](#getstatus)
* [Interfaces](#interfaces)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

### echo(...)

```typescript
echo(options: { value: string; }) => Promise<{ value: string; }>
```

| Param         | Type                            |
| ------------- | ------------------------------- |
| **`options`** | <code>{ value: string; }</code> |

**Returns:** <code>Promise&lt;{ value: string; }&gt;</code>

--------------------


### startRecording(...)

```typescript
startRecording(options?: RecordingOptions | undefined) => Promise<void>
```

| Param         | Type                                                          |
| ------------- | ------------------------------------------------------------- |
| **`options`** | <code><a href="#recordingoptions">RecordingOptions</a></code> |

--------------------


### stopRecording()

```typescript
stopRecording() => Promise<RecordingResult>
```

**Returns:** <code>Promise&lt;<a href="#recordingresult">RecordingResult</a>&gt;</code>

--------------------


### onResult(...)

```typescript
onResult(callback: (result: RecordingResult) => void) => Promise<void>
```

| Param          | Type                                                                             |
| -------------- | -------------------------------------------------------------------------------- |
| **`callback`** | <code>(result: <a href="#recordingresult">RecordingResult</a>) =&gt; void</code> |

--------------------


### getStatus()

```typescript
getStatus() => Promise<RecordingStatus>
```

**Returns:** <code>Promise&lt;<a href="#recordingstatus">RecordingStatus</a>&gt;</code>

--------------------


### Interfaces


#### RecordingOptions

| Prop              | Type                                     |
| ----------------- | ---------------------------------------- |
| **`quality`**     | <code>'low' \| 'medium' \| 'high'</code> |
| **`audiEnabled`** | <code>boolean</code>                     |


#### RecordingResult

| Prop           | Type                |
| -------------- | ------------------- |
| **`filePath`** | <code>string</code> |
| **`duration`** | <code>number</code> |
| **`size`**     | <code>number</code> |


#### RecordingStatus

| Prop              | Type                 |
| ----------------- | -------------------- |
| **`isRecording`** | <code>boolean</code> |
| **`duration`**    | <code>number</code>  |

</docgen-api>
