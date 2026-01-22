import sys
import os
import subprocess
from PyQt6.QtWidgets import (
    QApplication, QSystemTrayIcon, QMenu, QMessageBox,
    QMainWindow, QTextEdit, QVBoxLayout, QWidget, QLineEdit, QPushButton
)
from PyQt6.QtGui import QIcon
from PyQt6.QtCore import QTimer, QProcess


class UpdateWindow(QMainWindow):
    def __init__(self, parent=None):
        super().__init__(parent)
        self.setWindowTitle("Actualización del sistema")
        self.resize(800, 500)

        # Caja de texto para salida
        self.output = QTextEdit(self)
        self.output.setReadOnly(True)

        # Campo de contraseña
        self.password_input = QLineEdit(self)
        self.password_input.setEchoMode(QLineEdit.EchoMode.Password)
        self.password_input.setPlaceholderText("Introduce tu contraseña de sudo")

        # Botón para iniciar actualización
        self.start_button = QPushButton("Iniciar actualización")
        self.start_button.clicked.connect(self.start_update)

        # Layout
        layout = QVBoxLayout()
        layout.addWidget(self.output)
        layout.addWidget(self.password_input)
        layout.addWidget(self.start_button)

        container = QWidget()
        container.setLayout(layout)
        self.setCentralWidget(container)

        # Proceso
        self.process = None

    def append_output(self, text):
        self.output.append(text)
        self.output.ensureCursorVisible()

    def start_update(self):
        password = self.password_input.text().strip()
        if not password:
            QMessageBox.warning(self, "Error", "Debes introducir la contraseña de sudo.")
            return

        self.start_button.setEnabled(False)
        self.password_input.setEnabled(False)

        self.process = QProcess(self)
        self.process.setProgram("sudo")
        self.process.setArguments(["-S", "zypper", "dup", "-y"])

        # Conectar señales
        self.process.readyReadStandardOutput.connect(
            lambda: self.append_output(
                self.process.readAllStandardOutput().data().decode(errors="ignore")
            )
        )
        self.process.readyReadStandardError.connect(
            lambda: self.append_output(
                self.process.readAllStandardError().data().decode(errors="ignore")
            )
        )
        self.process.finished.connect(self.on_finished)

        # Iniciar proceso
        self.process.start()

        # Mandar contraseña al sudo
        self.process.write((password + "\n").encode())
        self.process.closeWriteChannel()

        self.append_output("=== Iniciando actualización del sistema... ===")

    def on_finished(self):
        self.append_output("=== Actualización completada ===")
        QMessageBox.information(self, "Finalizado", "La actualización ha terminado.")

    def closeEvent(self, event):
        # Oculta la ventana en vez de cerrar la app
        self.hide()
        event.ignore()


class UpdaterTrayApp:
    def __init__(self):
        self.app = QApplication(sys.argv)

        # Ruta base del script
        BASE_DIR = os.path.dirname(os.path.abspath(__file__))

        # Iconos
        self.icon_updated = QIcon(os.path.join(BASE_DIR, "Images/logo-updated.png"))
        self.icon_need_update = QIcon(os.path.join(BASE_DIR, "Images/logo-need-update.png"))

        # Tray
        self.tray = QSystemTrayIcon()
        self.tray.setToolTip("OpenSUSE Updater")
        self.tray.setIcon(self.icon_updated)
        self.tray.setVisible(True)

        # Menú
        menu = QMenu()
        menu.addAction("Comprobar actualizaciones", self.check_updates)
        menu.addAction("Actualizar sistema", self.update_system)
        menu.addSeparator()
        menu.addAction("Salir", self.app.quit)
        self.tray.setContextMenu(menu)

        self._last_state = None
        self.win = None  # ventana de actualización
        self.check_updates()

        self.timer = QTimer()
        self.timer.timeout.connect(self.check_updates)
        self.timer.start(30 * 60 * 1000)  # cada 30 min

    def _run(self, cmd):
        env = os.environ.copy()
        env["LANG"] = "C"
        env["LC_ALL"] = "C"
        return subprocess.run(cmd, capture_output=True, text=True, check=False, env=env)

    def _set_state(self, state, tooltip):
        if state == "updated":
            self.tray.setIcon(self.icon_updated)
        else:
            self.tray.setIcon(self.icon_need_update)

        self.tray.setToolTip(tooltip)
        if state != self._last_state:
            title = "Sistema actualizado" if state == "updated" else "Hay actualizaciones"
            self.tray.showMessage(title, tooltip, self.tray.icon())
        self._last_state = state

    def check_updates(self):
        try:
            lu = self._run(["zypper", "--no-refresh", "list-updates"])
            out_lu = lu.stdout or ""

            if "No updates found." in out_lu:
                self._set_state("updated", "Sistema actualizado ✔️")
                return

            dup = self._run(["zypper", "--non-interactive", "dup", "--dry-run"])
            out_dup = (dup.stdout or "") + (dup.stderr or "")

            if "Nothing to do." in out_dup:
                self._set_state("updated", "Sistema actualizado ✔️ (dry-run)")
                return

            self._set_state("needs_update", "Hay actualizaciones disponibles ⚠️")
        except Exception as e:
            QMessageBox.critical(None, "Error", f"No se pudo comprobar actualizaciones:\n{e}")

    def update_system(self):
        if self.win is None:
            self.win = UpdateWindow()
        self.win.show()
        self.win.raise_()
        self.win.activateWindow()

    def run(self):
        if self.icon_updated.isNull() or self.icon_need_update.isNull():
            self.tray.showMessage(
                "Aviso",
                "No se pudieron cargar los iconos. Revisa la carpeta Images/",
                self.tray.icon()
            )
        sys.exit(self.app.exec())


if __name__ == "__main__":
    UpdaterTrayApp().run()
