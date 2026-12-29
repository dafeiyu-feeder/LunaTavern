/** @type {import('tailwindcss').Config} */
export default {
    content: ['./index.html', './src/**/*.{ts,tsx}'],
    theme: {
        extend: {
            colors: {
                luna: {
                    bg: 'var(--luna-bg, #09090e)',
                    surface: 'var(--luna-surface, #13131d)',
                    elevated: 'var(--luna-elevated, #1c1b29)',
                    accent: 'var(--luna-accent, #a855f7)',
                    accent2: 'var(--luna-accent-2, #ec4899)',
                    text: 'var(--luna-text, #f5f3ff)',
                    muted: 'var(--luna-muted, #9b97b3)',
                    border: 'var(--luna-border, rgba(255,255,255,0.1))',
                },
            },
            boxShadow: {
                glass: '0 16px 48px rgba(0, 0, 0, 0.5)',
                glow: '0 0 28px rgba(168, 85, 247, 0.3)',
            },
        },
    },
    plugins: [],
};
