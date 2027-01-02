import React, { useEffect } from 'react';
import { useLunaStore } from './store/useLunaStore';
import { Sidebar } from './components/Sidebar';
import { DiscoverView } from './components/DiscoverView';
import { ChatView } from './components/ChatView';
import { CreateStudioView } from './components/CreateStudioView';
import { SettingsCenterView } from './components/SettingsCenterView';
import { BRAND_NAME } from './brand';

export const App: React.FC = () => {
    const initialized = useLunaStore((s) => s.initialized);
    const activeTab = useLunaStore((s) => s.activeTab);
    const toast = useLunaStore((s) => s.toast);
    const clearToast = useLunaStore((s) => s.clearToast);
    const bootstrap = useLunaStore((s) => s.bootstrap);

    useEffect(() => {
        void bootstrap();
    }, [bootstrap]);

    if (!initialized) {
        return (
            <div className="h-screen w-screen flex flex-col items-center justify-center bg-luna-bg text-luna-text gap-4">
                <img src="/icon.png" alt={BRAND_NAME} className="w-16 h-16 rounded-2xl shadow-glow animate-pulse" />
                <div className="text-sm text-luna-muted">正在启动 {BRAND_NAME} 桌面引擎...</div>
            </div>
        );
    }

    return (
        <div className="h-screen w-screen flex overflow-hidden bg-luna-bg text-luna-text relative">
            {/* Ambient Radial Glow */}
            <div
                className="pointer-events-none fixed inset-0 z-0 opacity-40"
                style={{
                    background:
                        'radial-gradient(circle at 18% 12%, color-mix(in srgb, var(--luna-accent) 24%, transparent), transparent 46%), radial-gradient(circle at 86% 88%, color-mix(in srgb, var(--luna-accent-2) 18%, transparent), transparent 42%)',
                }}
            />

            <Sidebar />

            <main className="flex-1 min-w-0 h-full relative z-10 overflow-hidden">
                {activeTab === 'discover' && <DiscoverView />}
                {activeTab === 'chat' && <ChatView />}
                {activeTab === 'create' && <CreateStudioView />}
                {activeTab === 'settings' && <SettingsCenterView />}
            </main>

            {/* Floating Toast Notification */}
            {toast && (
                <div
                    onClick={clearToast}
                    className={`fixed bottom-5 right-5 z-50 px-4 py-2.5 rounded-2xl text-xs font-medium shadow-glass cursor-pointer backdrop-blur-xl border transition ${
                        toast.kind === 'error'
                            ? 'bg-red-950/90 border-red-400/50 text-red-100'
                            : toast.kind === 'success'
                              ? 'bg-emerald-950/90 border-emerald-400/50 text-emerald-100'
                              : 'bg-luna-elevated/95 border-purple-400/40 text-white'
                    }`}
                >
                    {toast.message}
                </div>
            )}
        </div>
    );
};

export default App;
