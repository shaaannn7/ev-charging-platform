'use client';

import { motion, useReducedMotion } from 'motion/react';
import type { ReactNode } from 'react';

const EASE_OUT = [0.23, 1, 0.32, 1] as const;

interface AnimatedNavTabProps {
  active: boolean;
  onClick: () => void;
  icon: ReactNode;
  label: string;
}

/**
 * Animate UI-inspired tab primitive with a shared layoutId pill transition
 * and crisp GPU-only press feedback. Respects prefers-reduced-motion.
 */
export function AnimatedNavTab({ active, onClick, icon, label }: AnimatedNavTabProps) {
  const reduced = useReducedMotion();

  return (
    <button
      type="button"
      onClick={onClick}
      aria-current={active ? 'page' : undefined}
      className={`pressable relative flex min-h-[44px] w-full cursor-pointer items-center gap-2.5 rounded-lg px-3 py-2 text-left text-sm ${
        active ? 'text-[#8AE0A3] font-medium' : 'text-[#9299A3] hover:text-[#F5F6F7]'
      }`}
    >
      {active && (
        <motion.span
          layoutId="active-admin-tab"
          aria-hidden="true"
          className="absolute inset-0 rounded-lg bg-[#1A1D22]"
          transition={
            reduced
              ? { duration: 0 }
              : { type: 'spring', duration: 0.28, bounce: 0.12 }
          }
        />
      )}
      <span className="relative z-10 flex shrink-0 items-center">{icon}</span>
      <span className="relative z-10 truncate">{label}</span>
    </button>
  );
}

interface AnimatedSectionPanelProps {
  panelKey: string;
  children: ReactNode;
}

/**
 * Animate UI-inspired section panel transition (never animates from scale(0);
 * uses subtle scale(0.99) + translateY(6px) + opacity on GPU properties only).
 */
export function AnimatedSectionPanel({ panelKey, children }: AnimatedSectionPanelProps) {
  const reduced = useReducedMotion();

  return (
    <motion.div
      key={panelKey}
      initial={reduced ? { opacity: 0 } : { opacity: 0, transform: 'translateY(6px) scale(0.99)' }}
      animate={{ opacity: 1, transform: 'translateY(0px) scale(1)' }}
      transition={reduced ? { duration: 0.12 } : { duration: 0.22, ease: EASE_OUT }}
    >
      {children}
    </motion.div>
  );
}
