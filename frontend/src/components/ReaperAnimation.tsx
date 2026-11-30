
import { useEffect, useState } from 'react';
import reaperApproach from '../assets/reaper/reaper-approach.png';
import reaperWalk from '../assets/reaper/reaper-walk.png';
import reaperAccept from '../assets/reaper/reaper-action-accept.png';
import reaperModify from '../assets/reaper/reaper-action-modify.png';

type ReaperAction = 'accept' | 'modify';
type JumpDirection = 'left' | 'right';

interface ReaperAnimationProps {
  jumpTrigger: number;
  jumpDirection?: JumpDirection;
  jumpAction?: ReaperAction;
}

type AnimationPhase = 'idle' | 'jump';

function ReaperAnimation({
  jumpTrigger,
  jumpDirection = 'right',
  jumpAction,
}: ReaperAnimationProps) {
  const [idleStep, setIdleStep] = useState(0);
  const [phase, setPhase] = useState<AnimationPhase>('idle');
  const [activeAction, setActiveAction] =
    useState<ReaperAction>('accept');

  // Idle: alternate walking frames every 200ms.
  // First 2 seconds face left, next 2 seconds face right.
  useEffect(() => {
    if (phase !== 'idle') return;

    const interval = window.setInterval(() => {
      setIdleStep((current) => (current + 1) % 4);
    }, 1000);

    return () => window.clearInterval(interval);
  }, [phase]);

  // Jump when the next card arrives.
  useEffect(() => {
    if (jumpTrigger === 0) return;

    setActiveAction(
        jumpAction ?? (jumpDirection === 'right' ? 'accept' : 'modify')
    );
    setPhase('jump');;

    const jumpTimer = window.setTimeout(() => {
      setPhase('idle');
    }, 700);

    return () => window.clearTimeout(jumpTimer);
  }, [jumpTrigger]);

  const idleFrame =
    idleStep % 2 === 0 ? reaperApproach : reaperWalk;

  const facingLeft = idleStep < 2;

  // Use the colored sprite only while jumping.
const image =
  phase === 'jump'
    ? activeAction === 'accept'
      ? reaperAccept
      : reaperModify
    : idleFrame;

  const spriteClass =
    phase === 'jump'
      ? `reaper-animation__sprite--jump-${jumpDirection}`
      : '';

  return (
    <div className="reaper-animation" aria-hidden="true">
        <span
        style={{
            display: 'inline-flex',
            transformOrigin: 'bottom center',           
            transform:
            phase === 'jump' && jumpDirection === 'right'
                ? 'scaleX(-1)'
                : undefined,
        }}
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
        </span>
    </div>
    );
}

export default ReaperAnimation;
