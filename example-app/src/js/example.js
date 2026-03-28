import { MultiScreenRecorder } from 'capacitor-plugin-multiscreenrecorder';

const statusText = () => document.getElementById('statusText');
const statusDetail = () => document.getElementById('statusDetail');
const statusIndicator = () => document.getElementById('statusIndicator');
const statusIcon = () => document.getElementById('statusIcon');
const btnStart = () => document.getElementById('btnStart');
const btnStop = () => document.getElementById('btnStop');
const chipStatus = () => document.getElementById('chipStatus');
const infoFilePath = () => document.getElementById('infoFilePath');

function setRecordingState(recording) {
    const indicator = statusIndicator();
    const icon = statusIcon();
    const chip = chipStatus();

    if (recording) {
        indicator.classList.add('recording');
        icon.textContent = 'fiber_manual_record';
        btnStart().disabled = true;
        btnStop().disabled = false;
        chip.className = 'chip chip-recording';
        chip.innerHTML = '<span class="chip-dot"></span> Recording';
    } else {
        indicator.classList.remove('recording');
        icon.textContent = 'radio_button_unchecked';
        btnStart().disabled = false;
        btnStop().disabled = true;
        chip.className = 'chip chip-idle';
        chip.innerHTML = '<span class="chip-dot"></span> Idle';
    }
}

window.startRecording = async () => {
    try {
        statusText().textContent = 'Starting...';
        statusDetail().textContent = '';
        await MultiScreenRecorder.startRecording();
        statusText().textContent = 'Recording in progress';
        setRecordingState(true);
    } catch (e) {
        statusText().textContent = 'Failed to start';
        statusDetail().textContent = e.message;
        setRecordingState(false);
        console.error('Failed to start recording', e);
    }
};

window.stopRecording = async () => {
    try {
        statusText().textContent = 'Stopping...';
        const result = await MultiScreenRecorder.stopRecording();
        statusText().textContent = 'Recording saved';
        statusDetail().textContent = result.filePath || '';
        infoFilePath().textContent = result.filePath || '—';
        setRecordingState(false);
        console.log('Recording stopped', result);
    } catch (e) {
        statusText().textContent = 'Failed to stop';
        statusDetail().textContent = e.message;
        setRecordingState(false);
        console.error('Failed to stop recording', e);
    }
};

window.checkStatus = async () => {
    try {
        const result = await MultiScreenRecorder.getStatus();
        const recording = result.isRecording;
        statusText().textContent = recording ? 'Recording in progress' : 'Ready to record';
        setRecordingState(recording);
    } catch (e) {
        statusText().textContent = 'Error checking status';
        statusDetail().textContent = e.message;
        console.error('Failed to get status', e);
    }
};
