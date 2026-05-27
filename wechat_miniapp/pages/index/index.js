Page({
  data: {
    // 修改为你的 HTTPS 域名
    webUrl: 'https://verification-ethnic-burst-removal.trycloudflare.com/'
  },

  onLoad(options) {
    // 小程序与 web-view 之间的通信会携带 ? 参数
    // 可以从 options 中获取场景参数
  },

  onMessage(e) {
    // 接收 web-view 内 H5 发来的 postMessage
    console.log('message from webview:', e.detail.data)
  }
})
