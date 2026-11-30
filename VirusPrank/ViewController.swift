import UIKit
import AVFoundation

// ============================================================
// 假病毒恶作剧应用 —— 原生 iOS 实现
// 弹窗使用系统原生 UIAlertController（苹果风格：毛玻璃背景 + 圆角卡片）
// 纯娱乐用途，不联网、不读取隐私、不真实锁定设备。
// ============================================================

class ViewController: UIViewController, UITextFieldDelegate {

    // ---------- 配置 ----------
    private let correctPassword = "114514"
    private let totalMB: Float = 248

    // ---------- 下载界面 ----------
    private let downloadView = UIView()
    private let logoView = CubeLogoView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let cardView = UIView()
    private let cardTitleLabel = UILabel()
    private let percentLabel = UILabel()
    private let progressTrack = UIView()
    private let progressFill = UIView()
    private let speedLabel = UILabel()
    private let sizeLabel = UILabel()
    private let timeLabel = UILabel()
    private let noteLabel = UILabel()
    private var progressFillWidth: NSLayoutConstraint!

    // ---------- 锁定界面 ----------
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var shieldView: UIView?          // 拦截背景触摸
    private var nativeAlert: UIAlertController?
    private var locked = false

    // ---------- 全屏：隐藏状态栏（时间/信号/电量）----------
    override var prefersStatusBarHidden: Bool { true }

    // ---------- 全屏：隐藏底部小横条（Home Indicator）----------
    override var prefersHomeIndicatorAutoHidden: Bool { true }

    // 让子视图控制器（含系统弹窗）也遵循全屏设置
    override var childForStatusBarHidden: UIViewController? { nil }
    override var childForHomeIndicatorAutoHidden: UIViewController? { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.04, green: 0.10, blue: 0.04, alpha: 1)
        buildDownloadUI()
        startDownloadSimulation()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appBecameActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = view.bounds
    }

    // ============================================================
    // MARK: - 下载界面（我的世界启动器风格）
    // ============================================================
    private func buildDownloadUI() {
        downloadView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(downloadView)
        NSLayoutConstraint.activate([
            downloadView.topAnchor.constraint(equalTo: view.topAnchor),
            downloadView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            downloadView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            downloadView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        logoView.translatesAutoresizingMaskIntoConstraints = false
        downloadView.addSubview(logoView)
        NSLayoutConstraint.activate([
            logoView.centerXAnchor.constraint(equalTo: downloadView.centerXAnchor),
            logoView.topAnchor.constraint(equalTo: downloadView.topAnchor, constant: 150),
            logoView.widthAnchor.constraint(equalToConstant: 90),
            logoView.heightAnchor.constraint(equalToConstant: 90)
        ])

        titleLabel.text = "我的世界启动器"
        titleLabel.font = .boldSystemFont(ofSize: 30)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        downloadView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: downloadView.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: logoView.bottomAnchor, constant: 26)
        ])

        subtitleLabel.text = "Minecraft Launcher"
        subtitleLabel.font = .systemFont(ofSize: 14)
        subtitleLabel.textColor = UIColor.white.withAlphaComponent(0.45)
        subtitleLabel.textAlignment = .center
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        downloadView.addSubview(subtitleLabel)
        NSLayoutConstraint.activate([
            subtitleLabel.centerXAnchor.constraint(equalTo: downloadView.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6)
        ])

        // 下载卡片
        cardView.backgroundColor = UIColor(white: 0.07, alpha: 0.95)
        cardView.layer.cornerRadius = 12
        cardView.layer.borderColor = UIColor(red: 0.25, green: 0.42, blue: 0.20, alpha: 1).cgColor
        cardView.layer.borderWidth = 1
        cardView.translatesAutoresizingMaskIntoConstraints = false
        downloadView.addSubview(cardView)
        NSLayoutConstraint.activate([
            cardView.leadingAnchor.constraint(equalTo: downloadView.leadingAnchor, constant: 28),
            cardView.trailingAnchor.constraint(equalTo: downloadView.trailingAnchor, constant: -28),
            cardView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 44)
        ])

        cardTitleLabel.text = "正在下载核心组件"
        cardTitleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        cardTitleLabel.textColor = UIColor(white: 0.88, alpha: 1)
        cardTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(cardTitleLabel)
        NSLayoutConstraint.activate([
            cardTitleLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 18),
            cardTitleLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 18)
        ])

        percentLabel.text = "0%"
        percentLabel.font = .boldSystemFont(ofSize: 16)
        percentLabel.textColor = UIColor(red: 0.53, green: 0.82, blue: 0.34, alpha: 1)
        percentLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(percentLabel)
        NSLayoutConstraint.activate([
            percentLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -18),
            percentLabel.centerYAnchor.constraint(equalTo: cardTitleLabel.centerYAnchor)
        ])

        progressTrack.backgroundColor = UIColor(white: 0.13, alpha: 1)
        progressTrack.layer.cornerRadius = 6
        progressTrack.clipsToBounds = true
        progressTrack.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(progressTrack)
        NSLayoutConstraint.activate([
            progressTrack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 18),
            progressTrack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -18),
            progressTrack.topAnchor.constraint(equalTo: cardTitleLabel.bottomAnchor, constant: 16),
            progressTrack.heightAnchor.constraint(equalToConstant: 12)
        ])

        progressFill.backgroundColor = UIColor(red: 0.47, green: 0.78, blue: 0.28, alpha: 1)
        progressFill.translatesAutoresizingMaskIntoConstraints = false
        progressTrack.addSubview(progressFill)
        progressFillWidth = progressFill.widthAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            progressFill.leadingAnchor.constraint(equalTo: progressTrack.leadingAnchor),
            progressFill.topAnchor.constraint(equalTo: progressTrack.topAnchor),
            progressFill.bottomAnchor.constraint(equalTo: progressTrack.bottomAnchor),
            progressFillWidth
        ])

        speedLabel.text = "0 KB/s"
        sizeLabel.text = "0 / 248 MB"
        timeLabel.text = "剩余 --:--"
        [speedLabel, sizeLabel, timeLabel].forEach { lbl in
            lbl.font = .systemFont(ofSize: 11)
            lbl.textColor = UIColor.white.withAlphaComponent(0.42)
            lbl.translatesAutoresizingMaskIntoConstraints = false
            cardView.addSubview(lbl)
        }
        NSLayoutConstraint.activate([
            speedLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 18),
            speedLabel.topAnchor.constraint(equalTo: progressTrack.bottomAnchor, constant: 12),
            speedLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -18),

            sizeLabel.centerXAnchor.constraint(equalTo: cardView.centerXAnchor),
            sizeLabel.topAnchor.constraint(equalTo: speedLabel.topAnchor),

            timeLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -18),
            timeLabel.topAnchor.constraint(equalTo: speedLabel.topAnchor)
        ])

        noteLabel.text = "正在校验资源，请稍候…"
        noteLabel.font = .systemFont(ofSize: 13)
        noteLabel.textColor = UIColor.white.withAlphaComponent(0.65)
        noteLabel.textAlignment = .center
        noteLabel.translatesAutoresizingMaskIntoConstraints = false
        downloadView.addSubview(noteLabel)
        NSLayoutConstraint.activate([
            noteLabel.centerXAnchor.constraint(equalTo: downloadView.centerXAnchor),
            noteLabel.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: 24)
        ])
    }

    private func startDownloadSimulation() {
        var progress: Float = 0
        var stalledOnce = false

        Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { [weak self] timer in
            guard let self = self else { timer.invalidate(); return }

            // 在 37% 附近停顿，增加真实感
            if !stalledOnce && progress >= 37 {
                stalledOnce = true
                self.noteLabel.text = "正在解压资源包…"
                return
            }

            if progress >= 100 {
                progress = 100
                timer.invalidate()
                self.noteLabel.text = "下载完成，正在启动…"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                    self.enterLockScreen()
                }
                return
            }

            progress = min(100, progress + Float.random(in: 0.7...2.6))
            self.updateProgress(progress)
            if progress > 88 {
                self.noteLabel.text = "即将完成，请稍候…"
            }
        }
    }

    private func updateProgress(_ progress: Float) {
        let percent = Int(progress)
        percentLabel.text = "\(percent)%"
        let trackWidth = progressTrack.bounds.width
        progressFillWidth.constant = trackWidth * CGFloat(progress / 100)

        let loaded = totalMB * progress / 100
        sizeLabel.text = String(format: "%.0f / %.0f MB", loaded, totalMB)
        let speed = Float.random(in: 2...8)
        speedLabel.text = String(format: "%.1f MB/s", speed)
        let remain = max(0, (totalMB - loaded) / speed)
        timeLabel.text = String(format: "剩余 %.0f 秒", remain)
    }

    // ============================================================
    // MARK: - 锁定界面：全屏视频 + 原生弹窗
    // ============================================================
    private func enterLockScreen() {
        locked = true
        setupVideoBackground()
        // 让视频先播一小段，再弹原生对话框
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.presentLockAlert()
        }
    }

    private func setupVideoBackground() {
        guard let url = Bundle.main.url(forResource: "virus-bg", withExtension: "mp4") else {
            print("⚠️ 未找到 virus-bg.mp4")
            return
        }

        let player = AVPlayer(url: url)
        player.isMuted = true
        let layer = AVPlayerLayer(player: player)
        layer.frame = view.bounds
        layer.videoGravity = .resizeAspectFill
        view.layer.insertSublayer(layer, at: 0)

        self.player = player
        self.playerLayer = layer

        // 循环播放
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { [weak player] _ in
            player?.seek(to: .zero)
            player?.play()
        }
        player.play()

        // 移除下载界面
        UIView.animate(withDuration: 0.25, animations: {
            self.downloadView.alpha = 0
        }) { _ in
            self.downloadView.removeFromSuperview()
        }

        // 背景触摸拦截层（UIAlertController 本身已阻挡，这里再加一道保险）
        let shield = UIView(frame: view.bounds)
        shield.backgroundColor = .clear
        let tap = UITapGestureRecognizer(target: self, action: #selector(shieldTapped))
        shield.addGestureRecognizer(tap)
        view.addSubview(shield)
        shieldView = shield
    }

    @objc private func shieldTapped() {
        // 什么都不做：锁定界面下禁止一切背景交互
    }

    @objc private func appBecameActive() {
        guard locked else { return }
        // 回到前台时强制隐藏状态栏
        UIApplication.shared.isStatusBarHidden = true
        player?.play()
        // 若弹窗因切后台被系统收起，立刻重新弹出 —— 保证"无法退出"
        if nativeAlert?.isBeingPresented == false && presentedViewController == nil {
            presentLockAlert()
        }
    }

    // 系统试图 dismiss 弹窗时（如某种手势），阻止并立即重弹
    override func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        if locked && nativeAlert != nil && presentedViewController === nativeAlert {
            // 解锁流程会先把 nativeAlert 置 nil，所以这里只拦截非解锁的 dismiss
            super.dismiss(animated: false) { [weak self] in
                guard let self = self, self.locked, self.nativeAlert != nil else {
                    completion?()
                    return
                }
                self.presentLockAlert()
            }
        } else {
            super.dismiss(animated: flag, completion: completion)
        }
    }

    // ---------- 系统原生弹窗 ----------
    private func presentLockAlert(error: Bool = false) {
        let alert = UIAlertController(
            title: "你的手机已被锁定",
            message: error ? "密码错误，请重新输入" : "请输入正确密码以解锁",
            preferredStyle: .alert
        )

        // 系统原生密码输入框
        alert.addTextField { field in
            field.placeholder = "请输入密码"
            field.isSecureTextEntry = true
            field.keyboardType = .numberPad
            field.textAlignment = .center
            field.font = .systemFont(ofSize: 20, weight: .semibold)
            field.returnKeyType = .done
        }

        // 只有"解锁"按钮 —— 没有取消按钮，无法点其他东西
        let unlockAction = UIAlertAction(title: "解锁", style: .default) { [weak self, weak alert] _ in
            guard let self = self else { return }
            let input = alert?.textFields?.first?.text?.trimmingCharacters(in: .whitespaces) ?? ""
            if input == self.correctPassword {
                self.showSuccessAlert()
            } else {
                // 保持同一个弹窗，更新提示并抖动
                alert?.message = "密码错误，请重新输入"
                alert?.textFields?.first?.text = ""
                if let alert = alert { self.shake(alert.view) }
            }
        }
        alert.addAction(unlockAction)

        nativeAlert = alert
        present(alert, animated: true)
    }

    private func shake(_ view: UIView) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.values = [-10, 10, -8, 8, -5, 5, 0]
        animation.duration = 0.45
        view.layer.add(animation, forKey: "shake")
    }

    private func showSuccessAlert() {
        nativeAlert?.dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            self.player?.pause()

            let success = UIAlertController(
                title: "解锁成功！",
                message: "哈哈，被骗到了吧 😜\n这是一个恶作剧应用，你的手机很安全。",
                preferredStyle: .alert
            )
            let ok = UIAlertAction(title: "好的", style: .default) { _ in
                // 解锁后恢复正常交互
                self.locked = false
                self.shieldView?.removeFromSuperview()
            }
            success.addAction(ok)
            self.present(success, animated: true)
        }
    }
}

// ============================================================
// 我的世界草方块 Logo（纯代码绘制）
// ============================================================
class CubeLogoView: UIView {
    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let cx = rect.width / 2
        let cy = rect.height / 2
        let s = min(rect.width, rect.height) * 0.30

        // 顶面
        let top = UIBezierPath()
        top.move(to: CGPoint(x: cx, y: cy - s * 1.15))
        top.addLine(to: CGPoint(x: cx + s, y: cy - s * 0.55))
        top.addLine(to: CGPoint(x: cx, y: cy))
        top.addLine(to: CGPoint(x: cx - s, y: cy - s * 0.55))
        top.close()
        UIColor(red: 0.55, green: 0.82, blue: 0.35, alpha: 1).setFill()
        top.fill()

        // 左侧面
        let left = UIBezierPath()
        left.move(to: CGPoint(x: cx - s, y: cy - s * 0.55))
        left.addLine(to: CGPoint(x: cx, y: cy))
        left.addLine(to: CGPoint(x: cx, y: cy + s * 1.15))
        left.addLine(to: CGPoint(x: cx - s, y: cy + s * 0.6))
        left.close()
        UIColor(red: 0.34, green: 0.60, blue: 0.20, alpha: 1).setFill()
        left.fill()

        // 右侧面
        let right = UIBezierPath()
        right.move(to: CGPoint(x: cx + s, y: cy - s * 0.55))
        right.addLine(to: CGPoint(x: cx, y: cy))
        right.addLine(to: CGPoint(x: cx, y: cy + s * 1.15))
        right.addLine(to: CGPoint(x: cx + s, y: cy + s * 0.6))
        right.close()
        UIColor(red: 0.42, green: 0.72, blue: 0.26, alpha: 1).setFill()
        right.fill()

        // 描边
        UIColor.black.withAlphaComponent(0.55).setStroke()
        [top, left, right].forEach { path in
            path.lineWidth = 3
            path.stroke()
        }
        ctx.flush()
    }
}
