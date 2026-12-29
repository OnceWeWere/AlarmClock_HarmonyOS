import { window } from "@kit.ArkUI";

@Preview
@Component
struct ClockArea {
  // 用来配置CanvasRenderingContext2D对象的参数，包括是否开启抗锯齿，true表明开启抗锯齿。
  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  // 用来创建CanvasRenderingContext2D对象，通过在canvas中调用CanvasRenderingContext2D对象来绘制。
  private context: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private dial: ImageBitmap = new ImageBitmap('resources/rawfile/Image/ic_clock_pan.png');
  private hourHand: ImageBitmap = new ImageBitmap('resources/rawfile/Image/ic_hour_pointer.png');
  private minuteHand: ImageBitmap = new ImageBitmap('resources/rawfile/Image/ic_minute_pointer.png');
  private secondHand: ImageBitmap = new ImageBitmap('resources/rawfile/Image/ic_second_pointer.png');
  private drawTimer: number = -1;
  private canvasReady: boolean = false;
  private canvasVisible: boolean = true;
  @State windowWidth: number = 0;
  @State windowHeight: number = 0;
  @State @Watch('canvasSize_Change') canvasSize: number = 0;
  @State clockRadius: number = 124 // 表盘半径

  aboutToAppear(): void {
    // 获取屏幕窗口尺寸
    this.getWindowsSize()
  }

  aboutToDisappear(): void {
    this.canvasReady = false
    this.stopDrawTask()
    this.dial.close()
    this.hourHand.close()
    this.minuteHand.close()
    this.secondHand.close()
  }

  build() {
    if (this.canvasSize > 0) {
      Canvas(this.context) {
      }
      .width(this.canvasSize)
      .aspectRatio(1)
      .onReady(() => {
        this.context.translate(this.canvasSize / 2, this.canvasSize / 2)
        this.canvasReady = true
        this.StartDrawTask()
      })
      .onVisibleAreaChange([0], (isVisible: boolean) => {
        if (this.canvasVisible === isVisible) {
          return
        }
        this.canvasVisible = isVisible
        if (isVisible) {
          this.StartDrawTask()
        } else {
          this.stopDrawTask()
        }
      })
    }
  }

  async getWindowsSize() {
    try {
      const windowClass = await window.getLastWindow(getContext(this)); // 获取窗口实例
      const properties = windowClass.getWindowProperties(); // 获取窗口属性对象
      const rect = properties.windowRect; // 窗口矩形区域，包含宽高和位置

      this.windowWidth = rect.width; // 单位：px
      this.windowHeight = rect.height; // 单位：px

      // 根据窗口宽度设置画布大小（取较小边的70%）
      this.canvasSize = px2vp(Math.min(rect.width, rect.height) * 0.7);
      // this.canvasSize = Math.min(rect.width, rect.height) * 0.7;
      console.log(`窗口宽度: ${rect.width}, 高度: ${rect.height}, 画布大小: ${this.canvasSize}`);
    } catch (exception) {
      console.error('获取窗口属性失败: ' + JSON.stringify(exception));
    }
  }

  canvasSize_Change(changedPropertyName: string) {
    this.clockRadius = this.canvasSize / 2 - 2;
    console.log(`canvasSize:${this.canvasSize},clockRadius:${this.clockRadius}`)
  }

  private stopDrawTask(): void {
    if (this.drawTimer !== -1) {
      clearInterval(this.drawTimer)
      this.drawTimer = -1
    }
  }

  StartDrawTask(): void {
    if (!this.canvasReady || !this.canvasVisible) {
      return
    }
    this.DrawClockArea()
    if (this.drawTimer !== -1) {
      return
    }
    this.drawTimer = setInterval(() => {
      this.DrawClockArea()
    }, 1000)
  }

  // 表盘
  DrawPan() {
    // 以坐标为圆心，让图片展开
    this.context.beginPath()
    let imgWidth = this.clockRadius * 2
    this.context.drawImage(this.dial, -this.clockRadius, -this.clockRadius, imgWidth, imgWidth)
  }

  // 指针
  DrawPointer(degree: number, pointerImg: ImageBitmap): void {
    this.context.save()
    let angle = (degree + 180) * Math.PI / 180

    this.context.rotate(angle)
    this.context.beginPath()
    let imgWidth = 10
    this.context.drawImage(pointerImg, -imgWidth / 2, -this.clockRadius, imgWidth, this.clockRadius * 2)
    this.context.restore()
  }

  DrawClockArea() {
    // 删除画布上指定矩形区域内的所有像素，使其变为透明。
    this.context.clearRect(-this.canvasSize, -this.canvasSize, this.canvasSize * 2, this.canvasSize * 2)

    // 获取系统时间
    let date = new Date()
    let hours = date.getHours()
    let minutes = date.getMinutes()
    let seconds = date.getSeconds()

    this.DrawPan()
    this.DrawPointer(30 * (hours >= 12 ? hours - 12 : hours) + 0.5 * minutes, this.hourHand)
    this.DrawPointer(6 * minutes, this.minuteHand)
    this.DrawPointer(6 * seconds, this.secondHand)
  }
}


export default ClockArea



