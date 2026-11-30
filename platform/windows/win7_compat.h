/*************************************************************************/
/*  Windows 7 compatibility shims                                           */
/*  Best-effort: Godot 4.x upstream targets Windows 10 (WINVER 0x0A00).     */
/*  This build targets Windows 7 (0x0601), so Win8+ APIs used              */
/*  unconditionally by DisplayServerWindows need fallbacks.                */
/*************************************************************************/

#ifndef WIN7_COMPAT_H
#define WIN7_COMPAT_H

#if defined(_WIN32_WINNT) && _WIN32_WINNT < 0x0602

/* Pointer input (Windows Ink) does not exist on Windows 7. */
#ifndef WM_POINTERUPDATE
#define WM_POINTERUPDATE 0x0245
#endif
#ifndef WM_POINTERDOWN
#define WM_POINTERDOWN 0x0246
#endif
#ifndef WM_POINTERUP
#define WM_POINTERUP 0x0247
#endif
#ifndef WM_POINTERENTER
#define WM_POINTERENTER 0x0249
#endif
#ifndef WM_POINTERLEAVE
#define WM_POINTERLEAVE 0x024A
#endif

typedef int POINTER_INPUT_TYPE;
#define PT_POINTER 0x00000001
#define PT_PEN 0x00000002

#define PEN_MASK_PRESSURE 0x00000001
#define PEN_MASK_TILT_X 0x00000002
#define PEN_MASK_TILT_Y 0x00000004
#define PEN_FLAG_INVERTED 0x00000001
#define PEN_FLAG_ERASER 0x00000002
#define POINTER_MESSAGE_FLAG_FIRSTBUTTON 0x00000010
#define POINTER_MESSAGE_FLAG_SECONDBUTTON 0x00000020
#define POINTER_MESSAGE_FLAG_THIRDBUTTON 0x00000040
#define POINTER_MESSAGE_FLAG_FOURTHBUTTON 0x00000080
#define POINTER_MESSAGE_FLAG_FIFTHBUTTON 0x00000100

#define GET_POINTERID_WPARAM(wParam) (LOWORD(wParam))
#define IS_POINTER_FIRSTBUTTON_WPARAM(wParam) (0)
#define IS_POINTER_SECONDBUTTON_WPARAM(wParam) (0)
#define IS_POINTER_THIRDBUTTON_WPARAM(wParam) (0)
#define IS_POINTER_FOURTHBUTTON_WPARAM(wParam) (0)
#define IS_POINTER_FIFTHBUTTON_WPARAM(wParam) (0)

typedef struct tagPOINTER_PEN_INFO {
	UINT32 pointerId;
	INT32 penMask;
	INT32 penFlags;
	UINT32 pressure;
	INT32 tiltX;
	INT32 tiltY;
} POINTER_PEN_INFO;

static inline BOOL WINAPI GetPointerType(UINT32 p_pointer_id, POINTER_INPUT_TYPE *p_type) {
	(void)p_pointer_id;
	(void)p_type;
	return FALSE;
}

static inline BOOL WINAPI GetPointerPenInfo(UINT32 p_pointer_id, POINTER_PEN_INFO *p_info) {
	(void)p_pointer_id;
	(void)p_info;
	return FALSE;
}

#endif // _WIN32_WINNT < 0x0602

#if defined(_WIN32_WINNT) && _WIN32_WINNT < 0x0603

#ifndef WS_EX_NOREDIRECTIONBITMAP
#define WS_EX_NOREDIRECTIONBITMAP 0x00200000L
#endif

/* Per-monitor DPI APIs arrived in 8.1. On 7 the system DPI transform is used. */
static inline BOOL WINAPI LogicalToPhysicalPointForPerMonitorDPI(HWND p_hwnd, LPPOINT p_point) {
	(void)p_hwnd;
	(void)p_point;
	return TRUE;
}

static inline BOOL WINAPI PhysicalToLogicalPointForPerMonitorDPI(HWND p_hwnd, LPPOINT p_point) {
	(void)p_hwnd;
	(void)p_point;
	return TRUE;
}

/* shcore.dll is not present on Windows 7. The enum types are still declared by
   shellscalingapi.h, but the functions are gated behind NTDDI_WINBLUE. */
static inline HRESULT WINAPI GetDpiForMonitor(HMONITOR p_monitor, int p_type, UINT *p_x, UINT *p_y) {
	(void)p_monitor;
	(void)p_type;
	*p_x = 96;
	*p_y = 96;
	return E_FAIL;
}

static inline HRESULT WINAPI SetProcessDpiAwareness(int p_awareness) {
	(void)p_awareness;
	// Real API returns HRESULT (S_OK on success); SetProcessDPIAware returns BOOL.
	return SetProcessDPIAware() ? S_OK : E_FAIL;
}

#endif // _WIN32_WINNT < 0x0603

#endif // WIN7_COMPAT_H
