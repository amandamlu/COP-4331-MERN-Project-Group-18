
import { useEffect, useRef, useState } from 'react';

import reaperApproach from '../assets/reaper/reaper-approach.png';
import reaperWalk from '../assets/reaper/reaper-walk.png';
import reaperPrepare from '../assets/reaper/reaper-prepare.png';
import reaperAccept from '../assets/reaper/reaper-action-accept.png';
import reaperModify from '../assets/reaper/reaper-action-modify.png';

type ReaperAction = 'accept' | 'modify';
type JumpDirection = 'left' | 'right';

interface ReaperAnimationProps {
  action: ReaperAction | null;
  trigger: number;
  jumpTrigger: number;
  jumpDirection?: JumpDirection;
}

type AnimationPhase =
  | 'idle'
  | 'prepare'
  | 'accept'
  | 'modify'
  | 'jump';

function ReaperAnimation({
  action,
  trigger,
  jumpTrigger,
  jumpDirection = 'right',
}: ReaperAnimationProps) {
  const [idleStep, setIdleStep] = useState(0);
  const [phase, setPhase] = useState<AnimationPhase>('idle');
  const [activeAction, setActiveAction] =
    useState<ReaperAction>('accept');

  const fallbackTimer = useRef<number | null>(null);

  // Idle: alternate walking frames every 200ms.
  // First 2 seconds face left, next 2 seconds face right.
  useEffect(() => {
    if (phase !== 'idle') return;

    const interval = window.setInterval(() => {
      setIdleStep((current) => (current + 1) % 20);
    }, 200);

    return () => window.clearInterval(interval);
  }, [phase]);

  // Start the scythe reaction.
  useEffect(() => {
    if (!action || trigger === 0) return;

    if (fallbackTimer.current !== null) {
      window.clearTimeout(fallbackTimer.current);
    }

    setActiveAction(action);
    setPhase('prepare');

    const prepareTimer = window.setTimeout(() => {
      setPhase(action);
    }, 280);

    fallbackTimer.current = window.setTimeout(() => {
      setPhase('idle');
    }, 2600);

    return () => {
      window.clearTimeout(prepareTimer);

      if (fallbackTimer.current !== null) {
        window.clearTimeout(fallbackTimer.current);
      }
    };
  }, [action, trigger]);

  // Jump when the next card arrives.
  useEffect(() => {
    if (jumpTrigger === 0) return;

    if (fallbackTimer.current !== null) {
      window.clearTimeout(fallbackTimer.current);
      fallbackTimer.current = null;
    }

    setPhase('jump');

    const jumpTimer = window.setTimeout(() => {
      setPhase('idle');
    }, 560);

    return () => window.clearTimeout(jumpTimer);
  }, [jumpTrigger]);

  const idleFrame =
    idleStep % 2 === 0 ? reaperApproach : reaperWalk;

  const facingLeft = idleStep < 10;

  // IMPORTANT: The selected colored sprite stays visible
  // throughout preparation's action and the entire jump.
  let image = idleFrame;

  if (phase === 'prepare') {
    image = reaperPrepare;
  } else if (
    phase === 'accept' ||
    phase === 'modify' ||
    phase === 'jump'
  ) {
    image =
      activeAction === 'accept' ? reaperAccept : reaperModify;
  }

  const spriteClass =
    phase === 'jump'
      ? `reaper-animation__sprite--jump-${jumpDirection}`
      : '';

  return (
    <div
      className="reaper-animation"
      aria-hidden="true"
    >
      <img
        src={image}
        alt=""
        draggable={false}
        className={`reaper-animation__sprite ${spriteClass}`}
        style={{
          transform:
            phase === 'idle' && facingLeft
              ? 'scaleX(-1)'
              : undefined,
        }}
      />
    </div>
  );
}

export default ReaperAnimation;
