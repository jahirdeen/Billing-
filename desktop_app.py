import os
import sys
import time
import socket
import urllib.request
import subprocess
import atexit
import webview

APP_TITLE = "DEEN Billing"
PORT = 5000
HEALTH_URL = f"http://127.0.0.1:{PORT}/api/health"

server_process = None


def is_port_in_use(port):
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.settimeout(0.5)
        return s.connect_ex(('127.0.0.1', port)) == 0


def wait_for_server(url, timeout=15):
    start_time = time.time()
    while time.time() - start_time < timeout:
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'DEEN-Desktop'})
            with urllib.request.urlopen(req, timeout=1) as response:
                if response.status == 200:
                    return True
        except Exception:
            pass
        time.sleep(0.3)
    return False


def get_base_path():
    if getattr(sys, 'frozen', False):
        # Running as PyInstaller bundle
        return sys._MEIPASS
    return os.path.dirname(os.path.abspath(__file__))


def get_app_dir():
    if getattr(sys, 'frozen', False):
        return os.path.dirname(os.path.abspath(sys.executable))
    return os.path.dirname(os.path.abspath(__file__))


def find_node_executable(base_path, app_dir):
    candidates = [
        os.path.join(app_dir, 'node.exe'),
        os.path.join(app_dir, 'nodejs', 'node.exe'),
        os.path.join(base_path, 'node.exe'),
        os.path.join(base_path, 'nodejs', 'node.exe'),
        r"C:\Program Files\nodejs\node.exe",
        r"C:\Program Files (x86)\nodejs\node.exe",
    ]
    for c in candidates:
        if os.path.exists(c):
            return c

    # Fallback to system PATH
    import shutil
    which_node = shutil.which('node')
    if which_node:
        return which_node

    return 'node'


def find_server_js(base_path, app_dir):
    candidates = [
        os.path.join(app_dir, 'backend', 'src', 'server.js'),
        os.path.join(base_path, 'backend', 'src', 'server.js'),
        os.path.join(base_path, 'src', 'server.js'),
    ]
    for c in candidates:
        if os.path.exists(c):
            return c
    return candidates[0]


def find_icon(base_path, app_dir):
    candidates = [
        os.path.join(app_dir, 'deen_billing.ico'),
        os.path.join(base_path, 'deen_billing.ico'),
        os.path.join(app_dir, 'frontend', 'dist', 'favicon.ico'),
    ]
    for c in candidates:
        if os.path.exists(c):
            return c
    return None


def cleanup_server():
    global server_process
    if server_process is not None:
        try:
            server_process.terminate()
            server_process.wait(timeout=2)
        except Exception:
            try:
                server_process.kill()
            except Exception:
                pass
        server_process = None


atexit.register(cleanup_server)


def main():
    global server_process

    base_path = get_base_path()
    app_dir = get_app_dir()

    # Persistent user data directory
    appdata = os.environ.get('APPDATA')
    if appdata:
        data_dir = os.path.join(appdata, 'DEEN_Billing')
    else:
        data_dir = os.path.join(app_dir, 'data')
    os.makedirs(data_dir, exist_ok=True)

    # Check if server is already running on port 5000
    if not is_port_in_use(PORT):
        node_exe = find_node_executable(base_path, app_dir)
        server_js = find_server_js(base_path, app_dir)

        env = os.environ.copy()
        env['PORT'] = str(PORT)
        env['DEEN_DATA_DIR'] = data_dir

        # Look for static dist folder
        static_candidates = [
            os.path.join(app_dir, 'frontend', 'dist'),
            os.path.join(base_path, 'frontend', 'dist'),
            os.path.join(base_path, 'dist'),
        ]
        for s in static_candidates:
            if os.path.exists(os.path.join(s, 'index.html')):
                env['DEEN_STATIC_DIR'] = s
                break

        backend_dir = os.path.dirname(os.path.dirname(server_js))

        # Windows: hide console window
        startupinfo = None
        creationflags = 0
        if sys.platform == 'win32':
            startupinfo = subprocess.STARTUPINFO()
            startupinfo.dwFlags |= subprocess.STARTF_USESHOWWINDOW
            startupinfo.wShowWindow = subprocess.SW_HIDE
            creationflags = subprocess.CREATE_NO_WINDOW

        try:
            server_process = subprocess.Popen(
                [node_exe, server_js],
                cwd=backend_dir,
                env=env,
                startupinfo=startupinfo,
                creationflags=creationflags
            )
        except Exception as e:
            print(f"Error launching backend server: {e}")

    # Wait for server to become responsive
    ready = wait_for_server(HEALTH_URL, timeout=12)
    if not ready:
        print("Warning: Backend did not respond within timeout, opening window anyway...")

    icon_path = find_icon(base_path, app_dir)

    # Create PyWebView native window
    window = webview.create_window(
        title=APP_TITLE,
        url=f"http://127.0.0.1:{PORT}",
        width=1280,
        height=820,
        min_size=(960, 600),
        text_select=True,
        zoomable=True
    )

    def on_closed():
        cleanup_server()

    window.events.closed += on_closed

    # Start PyWebView with Windows WebView2 engine
    webview_kwargs = {
        'gui': 'edgechromium',
        'debug': False
    }
    if icon_path and os.path.exists(icon_path):
        webview_kwargs['icon'] = icon_path

    webview.start(**webview_kwargs)
    cleanup_server()


if __name__ == '__main__':
    main()

