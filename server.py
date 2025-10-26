import asyncio
import websockets                                   
from websockets.asyncio.server import serve                                                 
import keyboard                                  
import logging
import json

# Настройка логирования
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class PresentationController:
    def __init__(self):
        self.current_slide = 1
        self.total_slides = 10  # По умолчанию 10 слайдов
        self.has_presentation = True  # Предполагаем, что презентация есть
        self.in_slideshow = False
        
        # Карта клавиш для управления презентацией
        self.key_commands = {
            'left': 'left',           # Предыдущий слайд
            'right': 'right',         # Следующий слайд  
            'up': 'up',               # Первый слайд (в некоторых программах)
            'down': 'down',           # Последний слайд
            'space': 'space',         # Следующий слайд
            'enter': 'enter',         # Следующий слайд
            'pageup': 'page up',      # Предыдущий слайд
            'pagedown': 'page down',  # Следующий слайд
            'home': 'home',           # Первый слайд
            'end': 'end',             # Последний слайд
            'f5': 'f5',               # Начать презентацию
            'esc': 'esc',             # Выйти из презентации
            'b': 'b',                 # Черный экран
            'w': 'w',                 # Белый экран
        }
        
        logger.info("🎮 Presentation Controller initialized (keyboard mode)")
    
    def get_presentation_info(self):
        """Получить информацию о презентации"""
        # В этом упрощенном режиме мы предполагаем, что презентация запущена
        # и отслеживаем слайды на основе команд
        return {
            "current_slide": self.current_slide,
            "total_slides": self.total_slides,
            "has_presentation": self.has_presentation,
            "in_slideshow": self.in_slideshow
        }
    
    def goto_slide(self, slide_number):
        """Перейти к конкретному слайду (эмуляция через клавиши)"""
        try:
            slide_number = int(slide_number)
            if 1 <= slide_number <= self.total_slides:
                logger.info(f"🎯 Going to slide {slide_number}")
                
                if self.in_slideshow:
                    # В режиме презентации - используем Home + стрелки
                    keyboard.press_and_release('home')
                    
                    # "Перелистываем" до нужного слайда
                    for _ in range(slide_number - 1):
                        keyboard.press_and_release('right')
                        asyncio.sleep(0.1)  # Небольшая задержка между нажатиями
                    
                    self.current_slide = slide_number
                    return f"✅ Jumped to slide {slide_number}"
                else:
                    # Если не в режиме презентации, запускаем её
                    return self.start_presentation_from_slide(slide_number)
            else:
                return f"❌ Invalid slide number: {slide_number}"
                
        except Exception as e:
            logger.error(f"Error going to slide: {e}")
            return f"❌ Error: {str(e)}"
    
    def start_presentation_from_slide(self, start_slide=1):
        """Запустить презентацию с определенного слайда"""
        try:
            logger.info(f"🚀 Starting presentation from slide {start_slide}")
            
            # Запускаем презентацию
            keyboard.press_and_release('f5')
            self.in_slideshow = True
            
            # Если нужно начать не с первого слайда
            if start_slide > 1:
                # Даем время на запуск презентации
                asyncio.sleep(1)
                
                # Переходим к нужному слайду
                for _ in range(start_slide - 1):
                    keyboard.press_and_release('right')
                    asyncio.sleep(0.1)
            
            self.current_slide = start_slide
            return f"✅ Started presentation from slide {start_slide}"
            
        except Exception as e:
            logger.error(f"Error starting presentation: {e}")
            return f"❌ Error: {str(e)}"
    
    def previous_slide(self):
        """Предыдущий слайд"""
        logger.info("⬅️ Previous slide")
        if self.in_slideshow:
            keyboard.press_and_release('left')
            self.current_slide = max(1, self.current_slide - 1)
            return "✅ Previous slide"
        else:
            # Если не в режиме презентации, запускаем её
            return self.start_presentation()
    
    def next_slide(self):
        """Следующий слайд"""
        logger.info("➡️ Next slide")
        if self.in_slideshow:
            keyboard.press_and_release('right')
            self.current_slide = min(self.total_slides, self.current_slide + 1)
            return "✅ Next slide"
        else:
            # Если не в режиме презентации, запускаем её
            return self.start_presentation()
    
    def start_presentation(self):
        """Начать презентацию с первого слайда"""
        return self.start_presentation_from_slide(1)
    
    def stop_presentation(self):
        """Остановить презентацию"""
        logger.info("🛑 Stopping presentation")
        if self.in_slideshow:
            keyboard.press_and_release('esc')
            self.in_slideshow = False
            return "✅ Presentation stopped"
        else:
            return "ℹ️ No active presentation"
    
    def black_screen(self):
        """Черный экран"""
        logger.info("⚫ Black screen")
        if self.in_slideshow:
            keyboard.press_and_release('b')
            return "✅ Black screen"
        else:
            return "❌ Not in presentation mode"
    
    def white_screen(self):
        """Белый экран"""
        logger.info("⚪ White screen")
        if self.in_slideshow:
            keyboard.press_and_release('w')
            return "✅ White screen"
        else:
            return "❌ Not in presentation mode"
    
    def first_slide(self):
        """Первый слайд"""
        logger.info("📄 First slide")
        return self.goto_slide(1)
    
    def last_slide(self):
        """Последний слайд"""
        logger.info("📑 Last slide")
        return self.goto_slide(self.total_slides)
    
    def set_total_slides(self, count):
        """Установить общее количество слайдов"""
        self.total_slides = max(1, count)
        logger.info(f"📊 Total slides set to: {self.total_slides}")

# Создаем контроллер
controller = PresentationController()

async def handle_connection(websocket):
    client_address = websocket.remote_address
    logger.info(f"🔌 New connection from {client_address}")
    
    try:
        # Отправляем приветственное сообщение
        presentation_info = controller.get_presentation_info()
        welcome_message = {
            "type": "welcome",
            "message": "✅ Connected to Presentation Controller (Keyboard Mode)",
            "presentation_info": presentation_info
        }
        await websocket.send(json.dumps(welcome_message))
        
        async for message in websocket:
            logger.info(f"📨 Received: {message}")
            
            # Обработка команды установки количества слайдов
            if message.startswith('SET_SLIDES:'):
                slide_count = int(message.split(':')[1])
                controller.set_total_slides(slide_count)
                response = {
                    "type": "command_response",
                    "command": "set_slides",
                    "result": f"✅ Total slides set to {slide_count}"
                }
                await websocket.send(json.dumps(response))
                
            # Обработка команды перехода к слайду
            elif message.startswith('SLIDE:'):
                slide_num = int(message.split(':')[1])
                result = controller.goto_slide(slide_num)
                response = {
                    "type": "command_response",
                    "command": "goto_slide",
                    "result": result
                }
                await websocket.send(json.dumps(response))
                
            # Запрос информации о презентации
            elif message == 'GET_INFO':
                info = controller.get_presentation_info()
                response = {
                    "type": "presentation_info",
                    "data": info
                }
                await websocket.send(json.dumps(response))
                
            # Обычные команды управления
            else:
                command = message.lower().strip()
                result = ""
                
                if command == 'left': result = controller.previous_slide()
                elif command == 'right': result = controller.next_slide()
                elif command == 'start': result = controller.start_presentation()
                elif command == 'stop': result = controller.stop_presentation()
                elif command == 'black': result = controller.black_screen()
                elif command == 'white': result = controller.white_screen()
                elif command == 'first': result = controller.first_slide()
                elif command == 'last': result = controller.last_slide()
                elif command == 'space': 
                    keyboard.press_and_release('space')
                    result = "✅ Next slide (space)"
                    controller.current_slide = min(controller.total_slides, controller.current_slide + 1)
                elif command == 'esc':
                    keyboard.press_and_release('esc')
                    result = "✅ Presentation stopped"
                    controller.in_slideshow = False
                else: 
                    result = f"❌ Unknown command: {command}"
                
                response = {
                    "type": "command_response",
                    "command": command,
                    "result": result
                }
                await websocket.send(json.dumps(response))
            
            # Отправляем обновленную информацию о презентации
            updated_info = controller.get_presentation_info()
            info_message = {
                "type": "presentation_info",
                "data": updated_info
            }
            await websocket.send(json.dumps(info_message))
                
    except websockets.exceptions.ConnectionClosed:
        logger.info(f"🔌 Connection closed from {client_address}")
    except Exception as e:
        logger.error(f"❌ Error with client {client_address}: {e}")

async def main():
    # Запускаем сервер на всех интерфейсах
    server = await serve(
        handle_connection, 
        "0.0.0.0",
        8765
    )
    
    print("🎮 Presentation Remote Control Server Started! (Keyboard Mode)")
    print("📍 WebSocket: ws://0.0.0.0:8765")
    print("📍 Local: ws://localhost:8765")
    print("\n📋 Available commands:")
    print("← left    - Previous slide")
    print("→ right   - Next slide") 
    print("🚀 start  - Start presentation")
    print("🛑 stop   - Stop presentation")
    print("⚫ black  - Black screen")
    print("⚪ white  - White screen")
    print("📄 first  - First slide")
    print("📑 last   - Last slide")
    print("🎚️ SLIDE:X - Go to slide X")
    print("📊 SET_SLIDES:X - Set total slides to X")
    print("📊 GET_INFO - Get presentation info")
    print("\n⏹️ Press Ctrl+C to stop server")
    print("\n💡 Make sure:")
    print("   - PowerPoint or other presentation software is installed")
    print("   - Presentation file is open")
    print("   - App has focus when sending commands")
    
    try:
        await server.wait_closed()
    except KeyboardInterrupt:
        print("\n👋 Server stopped")

if __name__ == "__main__":
    try:
        import keyboard
        asyncio.run(main())
    except ImportError as e:
        print(f"❌ Required library not installed: {e}")
        print("💡 Run: pip install keyboard websockets")
    except Exception as e:
        print(f"❌ Error: {e}")