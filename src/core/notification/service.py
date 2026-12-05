from __future__ import annotations

from typing import TYPE_CHECKING
from PySide6.QtCore import QObject, Signal, Slot, QUrl
from PySide6.QtMultimedia import QSoundEffect
from pathlib import Path

from loguru import logger

from src.core.storage.directories import ASSETS_PATH, CUSTOM_AUDIO_PATH

from .model import NotificationLevel, NotificationProviderConfig

if TYPE_CHECKING:
    from src.core.notification.manager import NotificationManager
    from src.core.config.manager import ConfigManager


class NotificationService(QObject):
    """通知服务类，管理所有通知相关功能"""
    
    notificationProvidersChanged = Signal()
    
    def __init__(self, notification_manager: "NotificationManager", config_manager: "ConfigManager") -> None:
        super().__init__()
        self.notification_manager: "NotificationManager" = notification_manager
        self.config_manager: "ConfigManager" = config_manager
        self._sound_effects: dict[str, QSoundEffect] = {}
        
    @property
    def notificationProviders(self):
        """
        获取所有已注册的通知提供者信息，用于QML界面显示
        """
        return self.notification_manager.get_providers()

    @Slot(str, bool)
    def setNotificationProviderEnabled(self, provider_id: str, enabled: bool) -> None:
        """
        设置特定通知提供者的启用状态
        """
        if provider_id not in self.config_manager.notifications.providers:
            self.config_manager.notifications.providers[provider_id] = NotificationProviderConfig()
        self.config_manager.notifications.providers[provider_id].enabled = enabled

    @Slot(str, bool)
    def setNotificationProviderSystemNotify(self, provider_id: str, use_system: bool) -> None:
        """
        设置特定通知提供者是否使用系统通知
        """
        if provider_id not in self.config_manager.notifications.providers:
            self.config_manager.notifications.providers[provider_id] = NotificationProviderConfig()
        self.config_manager.notifications.providers[provider_id].use_system_notify = use_system

    @Slot(str, bool)
    def setNotificationProviderAppNotify(self, provider_id: str, use_app: bool) -> None:
        """
        设置特定通知提供者是否使用应用内通知
        """
        if provider_id not in self.config_manager.notifications.providers:
            self.config_manager.notifications.providers[provider_id] = NotificationProviderConfig()
        self.config_manager.notifications.providers[provider_id].use_app_notify = use_app

    # === 声音管理方法 ===
    @Slot(int, str)
    def setLevelSound(self, level: int, sound: str) -> None:
        """设置通知级别对应的声音文件"""
        if not hasattr(self.config_manager.notifications, 'level_sounds'):
            self.config_manager.notifications.level_sounds = {}
        self.config_manager.notifications.level_sounds[level] = sound
        self.config_manager.configChanged.emit()
        logger.debug(f"Set sound for level {level}: {sound}")

    @Slot(int, result=str)
    def getLevelSound(self, level: int) -> str:
        """获取通知级别对应的声音文件"""
        if not hasattr(self.config_manager.notifications, 'level_sounds'):
            return ""
        level_sounds = self.config_manager.notifications.level_sounds
        return level_sounds.get(level) or level_sounds.get(str(level), "")

    @Slot(int, result=float)
    def getNotificationVolume(self) -> float:
        """获取全局通知音量"""
        return getattr(self.config_manager.notifications, 'volume', 1.0)

    @Slot(float)
    def setNotificationVolume(self, volume: float) -> None:
        """设置全局通知音量"""
        self.config_manager.notifications.volume = volume

    @Slot(bool)
    def setNotificationsEnabled(self, enabled: bool) -> None:
        """设置全局通知启用状态"""
        self.config_manager.notifications.enabled = enabled

    @Slot(result=bool)
    def getNotificationsEnabled(self) -> bool:
        """获取全局通知启用状态"""
        return getattr(self.config_manager.notifications, 'enabled', True)

    # === 全局级别声音控制 ===
    @Slot(str, int, result=str)
    def getNotificationProviderLevelSound(self, provider_id: str, level: int) -> str:
        """获取全局级别声音路径（忽略provider_id参数）"""
        return self.getLevelSound(level)

    @Slot(str, int, str)
    def setNotificationProviderLevelSound(self, provider_id: str, level: int, sound: str) -> None:
        """设置全局级别声音路径（忽略provider_id参数）"""
        self.setLevelSound(level, sound)

    @Slot(int, result=str)
    def getGlobalLevelSound(self, level: int) -> str:
        """获取全局级别声音路径"""
        return self.getLevelSound(level)

    @Slot(int, str)
    def setGlobalLevelSound(self, level: int, sound: str) -> None:
        """设置全局级别声音路径"""
        self.setLevelSound(level, sound)

    @Slot(result=float)
    def getGlobalVolume(self) -> float:
        """获取全局通知音量"""
        return getattr(self.config_manager.notifications, 'volume', 1.0)

    @Slot(float)
    def setGlobalVolume(self, volume: float) -> None:
        """设置全局通知音量"""
        self.config_manager.notifications.volume = volume

    @Slot(result=float)
    def getGlobalNotificationVolume(self):
        """获取全局通知音量"""
        return self.getNotificationVolume()

    @Slot(float)
    def setGlobalNotificationVolume(self, volume):
        """设置全局通知音量"""
        self.setNotificationVolume(volume)

    # === 声音播放方法 ===
    @Slot(int)
    def playNotificationSoundLevel(self, level):
        """播放指定级别的通知声音（使用全局配置）"""
        self.playNotificationSound("global", level)

    @Slot(str, int, str)
    def playNotificationSound(self, provider_id: str, level: int, sound: str = "") -> None:
        """播放通知铃声。sound 非空时表示上课/下课/预备铃的键名，优先使用该铃铛的自定义音频"""
        try:
            if not self.getNotificationsEnabled():
                return

            # 获取全局级别声音配置
            global_level_sounds = getattr(self.config_manager.notifications, 'level_sounds', {})
            # 同时尝试整数键和字符串键，确保持有配置都能正常工作
            custom_sound = global_level_sounds.get(level) or global_level_sounds.get(str(level), "")

            # 根据级别设置默认声音文件
            level_audio_mapping = {
                0: "info.wav",      # INFO级别
                1: "announcement.wav", # ANNOUNCEMENT级别
                2: "warning.wav",   # WARNING级别
                3: "system.wav",    # SYSTEM级别
            }

            if sound:
                # 铃铛：该铃铛自定义 > 级别自定义 > 内置铃声
                bell_sounds = getattr(self.config_manager.notifications, 'bell_sounds', {})
                bell_custom = bell_sounds.get(sound, "")
                if bell_custom:
                    sound_file = self._resolve_custom_sound(bell_custom)
                elif custom_sound:
                    sound_file = self._resolve_custom_sound(custom_sound)
                else:
                    sound_file = str(ASSETS_PATH / "audio" / f"{sound}.wav")
            elif custom_sound:
                sound_file = self._resolve_custom_sound(custom_sound)
            else:
                audio_filename = level_audio_mapping.get(level, "info.wav")
                sound_file = str(ASSETS_PATH / "audio" / audio_filename)

            # 检查声音文件是否存在
            if not Path(sound_file).exists():
                return

            # 使用Qt的QSoundEffect播放声音
            # 同一 provider/level 可能播放不同铃声，按具体文件区分缓存
            effect_key = f"{provider_id}_{level}_{Path(sound_file).name}"
            
            # 获取或创建声音效果对象
            if effect_key not in self._sound_effects:
                self._sound_effects[effect_key] = QSoundEffect()
            
            effect = self._sound_effects[effect_key]
            
            # 设置声音源
            source_url = QUrl.fromLocalFile(sound_file)
            effect.setSource(source_url)
            
            # 设置音量
            volume = self.getNotificationVolume()
            effect.setVolume(volume)
            
            # 播放声音
            effect.play()
            
        except Exception as e:
            logger.error(f"Failed to play notification sound for provider {provider_id}, level {level}: {e}")

    @staticmethod
    def _resolve_custom_sound(value: str) -> str:
        """解析自定义音频路径：绝对路径直接使用，相对路径优先用户音频目录"""
        sound_path = Path(value)
        if sound_path.is_absolute():
            return str(sound_path)
        user_audio = CUSTOM_AUDIO_PATH / sound_path
        return str(user_audio if user_audio.is_file() else ASSETS_PATH / "audio" / sound_path)

    # === 上下课铃设置 ===
    @Slot(str, result=str)
    def getBellSound(self, key: str) -> str:
        """获取指定铃铛的自定义音频（空 = 使用内置铃声）"""
        bell_sounds = getattr(self.config_manager.notifications, 'bell_sounds', {})
        return bell_sounds.get(key, "")

    @Slot(str, str)
    def setBellSound(self, key: str, sound: str) -> None:
        """设置指定铃铛的自定义音频"""
        if not hasattr(self.config_manager.notifications, 'bell_sounds'):
            self.config_manager.notifications.bell_sounds = {}
        self.config_manager.notifications.bell_sounds[key] = sound
        self.config_manager.configChanged.emit()

    @Slot(str)
    def playBellSound(self, key: str) -> None:
        """试听指定铃铛（与上下课时实际播放的铃声一致）"""
        self.playNotificationSound("global", NotificationLevel.ANNOUNCEMENT, key)

    @Slot(str, result=bool)
    def selectBellSound(self, key: str) -> bool:
        """选择并设置指定铃铛的自定义音频"""
        relative_path = self._select_and_copy_sound()
        if not relative_path:
            return False
        self.setBellSound(key, relative_path)
        return True

    @Slot(int, result=bool)
    def selectNotificationSound(self, level: int) -> bool:
        """选择并设置通知声音文件"""
        relative_path = self._select_and_copy_sound()
        if not relative_path:
            return False
        self.setLevelSound(level, relative_path)
        return True

    def _select_and_copy_sound(self) -> str:
        """打开文件选择器，把选中音频复制到用户音频目录并返回相对路径（失败返回空串）"""
        try:
            from PySide6.QtWidgets import QFileDialog
            import shutil

            dialog = QFileDialog()
            dialog.setFileMode(QFileDialog.FileMode.ExistingFile)
            dialog.setNameFilter("Audio Files (*.wav *.mp3 *.ogg)")
            dialog.setWindowTitle("Select Notification Sound")

            if dialog.exec() != QFileDialog.DialogCode.Accepted:
                return ""
            selected_files = dialog.selectedFiles()
            if not selected_files:
                return ""

            source_path = Path(selected_files[0])
            CUSTOM_AUDIO_PATH.mkdir(parents=True, exist_ok=True)
            target_path = CUSTOM_AUDIO_PATH / source_path.name
            if source_path.resolve() != target_path.resolve():
                suffix = 1
                while target_path.exists() or target_path.is_symlink():
                    target_path = CUSTOM_AUDIO_PATH / f"{source_path.stem}-{suffix}{source_path.suffix}"
                    suffix += 1
                # Keep user-selected sounds separate from bundled assets.
                shutil.copy2(source_path, target_path)

            # Preserve the existing relative-path configuration format.
            relative_path = target_path.relative_to(CUSTOM_AUDIO_PATH)
            logger.debug(f"Copied notification sound from {source_path} to {target_path}, saved as relative path: {relative_path}")
            return str(relative_path)

        except Exception as e:
            logger.error(f"Failed to select and copy notification sound: {e}")
            return ""