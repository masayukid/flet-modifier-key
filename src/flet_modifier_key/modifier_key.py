from typing import Any, Optional
from flet.core.control import Control
from flet.core.ref import Ref
from flet.core.types import OptionalControlEventCallable


class ModifierKey(Control):
    """
    A control that tracks the state of modifier keys (Shift, Ctrl, Alt, Meta).
    
    This control allows you to check the state of modifier keys at any time,
    useful for implementing custom behaviors like:
    - Different scroll behaviors when Alt or Ctrl is pressed
    - Multi-selection with Shift+Click
    - Custom keyboard shortcuts
    
    Example:
        ```python
        import flet as ft
        from flet_modifier_key import ModifierKey
        
        def main(page: ft.Page):
            mk = ModifierKey(on_change=lambda e: print(f"Keys: {e.data}"))
            
            def on_click(e):
                if mk.shift:
                    print("Shift+Click!")
                elif mk.control:
                    print("Ctrl+Click!")
            
            page.add(
                mk,
                ft.ElevatedButton("Click me", on_click=on_click)
            )
        
        ft.app(target=main)
        ```
    
    Properties:
        shift: Whether the Shift key is currently pressed
        control: Whether the Control (Ctrl) key is currently pressed
        alt: Whether the Alt key is currently pressed
        meta: Whether the Meta key (Windows/Command) is currently pressed
    """
    
    def __init__(
        self,
        ref: Optional[Ref] = None,
        disabled: Optional[bool] = None,
        visible: Optional[bool] = None,
        data: Any = None,
        on_change: OptionalControlEventCallable = None,
    ):
        Control.__init__(
            self,
            ref=ref,
            disabled=disabled,
            visible=visible,
            data=data,
        )

        self.on_change = on_change
    
    def _get_control_name(self):
        return "modifier_key"
        
    @property
    def shift(self) -> bool:
        """Returns True if the Shift key is currently pressed"""
        return self._get_attr("shift") == "true"
    
    @property
    def control(self) -> bool:
        """Returns True if the Control (Ctrl) key is currently pressed"""
        return self._get_attr("control") == "true"
    
    @property
    def alt(self) -> bool:
        """Returns True if the Alt key is currently pressed"""
        return self._get_attr("alt") == "true"
    
    @property
    def meta(self) -> bool:
        """Returns True if the Meta key (Windows/Command) is currently pressed"""
        return self._get_attr("meta") == "true"

    @property
    def on_change(self) -> OptionalControlEventCallable:
        return self._get_event_handler("change")
    
    @on_change.setter
    def on_change(self, handler: OptionalControlEventCallable):
        self._add_event_handler("change", handler)
