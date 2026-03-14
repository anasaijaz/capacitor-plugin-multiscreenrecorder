import { MultiScreenRecorder } from 'capacitor-plugin-multiscreenrecorder';

window.testEcho = () => {
    const inputValue = document.getElementById("echoInput").value;
    MultiScreenRecorder.echo({ value: inputValue })
}
