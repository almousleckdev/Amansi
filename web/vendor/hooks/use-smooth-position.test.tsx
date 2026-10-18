import { act, renderHook } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { useSmoothPosition } from "./use-smooth-position";

describe("useSmoothPosition", () => {
  beforeEach(() => {
    vi.useFakeTimers({ toFake: ["requestAnimationFrame", "cancelAnimationFrame", "performance"] });
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it("shows nothing without a position", () => {
    const { result } = renderHook(() => useSmoothPosition(null, 4000));

    expect(result.current).toBeNull();
  });

  it("starts exactly where the first position is", () => {
    const { result } = renderHook(() => useSmoothPosition({ lat: 12.6, lng: -8 }, 4000));

    expect(result.current).toEqual({ lat: 12.6, lng: -8 });
  });

  it("glides to a new position instead of jumping", () => {
    const { result, rerender } = renderHook(({ target }) => useSmoothPosition(target, 4000), {
      initialProps: { target: { lat: 12.6, lng: -8 } },
    });

    rerender({ target: { lat: 12.7, lng: -8.2 } });
    act(() => {
      vi.advanceTimersByTime(2000);
    });

    expect(result.current!.lat).toBeGreaterThan(12.6);
    expect(result.current!.lat).toBeLessThan(12.7);
    expect(result.current!.lng).toBeLessThan(-8);
    expect(result.current!.lng).toBeGreaterThan(-8.2);
  });

  it("arrives at the new position when the time is up", () => {
    const { result, rerender } = renderHook(({ target }) => useSmoothPosition(target, 4000), {
      initialProps: { target: { lat: 12.6, lng: -8 } },
    });

    rerender({ target: { lat: 12.7, lng: -8.2 } });
    act(() => {
      vi.advanceTimersByTime(4500);
    });

    expect(result.current).toEqual({ lat: 12.7, lng: -8.2 });
  });

  it("goes on from where it is when the rider moves again halfway", () => {
    const { result, rerender } = renderHook(({ target }) => useSmoothPosition(target, 4000), {
      initialProps: { target: { lat: 12.6, lng: -8 } },
    });
    rerender({ target: { lat: 12.7, lng: -8 } });
    act(() => {
      vi.advanceTimersByTime(2000);
    });
    const halfway = result.current!.lat;

    rerender({ target: { lat: 12.8, lng: -8 } });
    act(() => {
      vi.advanceTimersByTime(100);
    });

    expect(result.current!.lat).toBeGreaterThanOrEqual(halfway);
    expect(result.current!.lat).toBeLessThan(12.8);
  });

  it("forgets the position when there is none any more", () => {
    const { result, rerender } = renderHook(({ target }) => useSmoothPosition(target, 4000), {
      initialProps: { target: { lat: 12.6, lng: -8 } as { lat: number; lng: number } | null },
    });

    rerender({ target: null });

    expect(result.current).toBeNull();
  });
});
