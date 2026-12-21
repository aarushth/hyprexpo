#pragma once

#include <hyprland/src/render/OpenGL.hpp>
#include <hyprland/src/render/Renderer.hpp>
#include <hyprland/src/pointer/cursor/CursorShapeOverrideController.hpp>
#include <hyprland/src/layout/LayoutManager.hpp>
#include <hyprland/src/desktop/view/window/Window.hpp>

// Hyprland headers whose location/API changed after v0.57.0.
// Picks whichever layout the Hyprland we're compiling against ships, so the
// plugin builds both against the pinned release and against Hyprland main.

// --- event loop (managers/eventLoop -> eventLoop) ---
#if __has_include(<hyprland/src/eventLoop/EventLoopManager.hpp>)
#include <hyprland/src/eventLoop/EventLoopManager.hpp>
#include <hyprland/src/eventLoop/EventLoopTimer.hpp>
#else
#include <hyprland/src/managers/eventLoop/EventLoopManager.hpp>
#include <hyprland/src/managers/eventLoop/EventLoopTimer.hpp>
#endif

// --- input (managers/input -> input) ---
#if __has_include(<hyprland/src/input/InputManager.hpp>)
#include <hyprland/src/input/InputManager.hpp>
#include <hyprland/src/input/trackpad/GestureTypes.hpp>
#include <hyprland/src/input/trackpad/TrackpadGestures.hpp>
#include <hyprland/src/input/trackpad/gestures/ITrackpadGesture.hpp>
#else
#include <hyprland/src/managers/input/InputManager.hpp>
#include <hyprland/src/managers/input/trackpad/GestureTypes.hpp>
#include <hyprland/src/managers/input/trackpad/TrackpadGestures.hpp>
#include <hyprland/src/managers/input/trackpad/gestures/ITrackpadGesture.hpp>
#endif

// --- seat (managers/SeatManager -> seat/SeatManager) ---
#if __has_include(<hyprland/src/seat/SeatManager.hpp>)
#include <hyprland/src/seat/SeatManager.hpp>
#else
#include <hyprland/src/managers/SeatManager.hpp>
#endif

// --- workspace state / placement ---
#if __has_include(<hyprland/src/state/WorkspaceState.hpp>)
#include <hyprland/src/state/WorkspaceState.hpp>
#include <hyprland/src/state/WorkspacePlacementController.hpp>
namespace HyprexpoCompat {
inline auto& workspaceState() {
    return State::workspaceState();
}
inline auto& workspacePlacement() {
    return State::workspacePlacementController();
}
}
#else
#include <hyprland/src/state/workspace/State.hpp>
#include <hyprland/src/state/workspace/PlacementController.hpp>
namespace HyprexpoCompat {
inline auto& workspaceState() {
    return State::Workspace::state();
}
inline auto& workspacePlacement() {
    return State::Workspace::placementController();
}
}
#endif

// --- manager globals (g_pFoo -> Namespace::mgr()) ---
// The global->accessor refactor landed together with the eventLoop/ move.
#if __has_include(<hyprland/src/eventLoop/EventLoopManager.hpp>)
#define HYPREXPO_HL_ACCESSORS 1
using CEventLoopTimer = EventLoop::CEventLoopTimer;
namespace HyprexpoCompat {
inline auto& inputManager() {
    return Input::mgr();
}
inline auto& seatManager() {
    return Seat::mgr();
}
inline auto& eventLoop() {
    return EventLoop::mgr();
}
inline auto& trackpadGestures() {
    return Input::Trackpad::gestures();
}
inline auto& cursorOverride() {
    return Pointer::Cursor::overrideController();
}
inline auto& renderer() {
    return Render::renderer();
}
inline auto& gl() {
    return Render::GL::gl();
}
inline auto& layoutManager() {
    return Layout::mgr();
}
}
#else
namespace HyprexpoCompat {
inline auto& inputManager() {
    return g_pInputManager;
}
inline auto& seatManager() {
    return g_pSeatManager;
}
inline auto& eventLoop() {
    return g_pEventLoopManager;
}
inline auto& trackpadGestures() {
    return g_pTrackpadGestures;
}
inline auto& cursorOverride() {
    return Pointer::Cursor::overrideController;
}
inline auto& renderer() {
    return g_pHyprRenderer;
}
inline auto& gl() {
    return Render::GL::g_pHyprOpenGL;
}
inline auto& layoutManager() {
    return g_layoutManager;
}
}
#endif
