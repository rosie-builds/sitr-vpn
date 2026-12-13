package com.mohamednitro.sitr

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.wireguard.android.backend.Backend
import com.wireguard.android.backend.GoBackend
import com.wireguard.android.backend.Tunnel
import com.wireguard.config.Config
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.StringReader
import java.util.concurrent.Executors

/**
 * Bridges Flutter to the official WireGuard for Android tunnel library.
 *
 * GoBackend owns the real VpnService (declared by the library's own manifest): it builds the
 * TUN interface, hands the file descriptor to wireguard-go, and runs the userspace WireGuard
 * implementation inside that tunnel. Nothing here fakes a connection: setState(UP) only
 * returns after the tunnel is actually established, and it throws if Android has not granted
 * VPN consent.
 */
class VpnController(private val context: Context) : EventChannel.StreamHandler {
    private val backend: Backend by lazy { GoBackend(context) }
    private val executor = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    @Volatile private var tunnel: WgTunnel? = null
    @Volatile private var sink: EventChannel.EventSink? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        sink = events
    }

    override fun onCancel(arguments: Any?) {
        sink = null
    }

    fun version(): String = try {
        backend.version ?: "WireGuard"
    } catch (e: Exception) {
        "WireGuard"
    }

    fun up(name: String, configText: String, result: MethodChannel.Result) {
        executor.execute {
            try {
                val config = Config.parse(BufferedReader(StringReader(configText)))
                val t = WgTunnel(sanitizeName(name)) { state -> emit(state) }
                backend.setState(t, Tunnel.State.UP, config)
                tunnel = t
                main.post { result.success(null) }
            } catch (e: Exception) {
                main.post { result.error("tunnel_up_failed", e.message ?: e.toString(), null) }
            }
        }
    }

    fun down(result: MethodChannel.Result) {
        executor.execute {
            val current = tunnel
            try {
                if (current != null) {
                    backend.setState(current, Tunnel.State.DOWN, null)
                }
                main.post { result.success(null) }
            } catch (e: Exception) {
                main.post { result.error("tunnel_down_failed", e.message ?: e.toString(), null) }
            } finally {
                tunnel = null
            }
        }
    }

    fun status(result: MethodChannel.Result) {
        executor.execute {
            val payload = try {
                val current = tunnel
                if (current == null) {
                    mapOf("state" to Tunnel.State.DOWN.name, "rx" to 0L, "tx" to 0L)
                } else {
                    val state = backend.getState(current)
                    val stats = if (state == Tunnel.State.UP) backend.getStatistics(current) else null
                    mapOf(
                        "state" to state.name,
                        "rx" to (stats?.totalRx() ?: 0L),
                        "tx" to (stats?.totalTx() ?: 0L),
                    )
                }
            } catch (e: Exception) {
                mapOf("state" to Tunnel.State.DOWN.name, "rx" to 0L, "tx" to 0L)
            }
            main.post { result.success(payload) }
        }
    }

    private fun emit(state: Tunnel.State) {
        main.post { sink?.success(state.name) }
    }

    /** WireGuard interface names are 1-15 chars of [A-Za-z0-9_=+.-]; Arabic names get mapped. */
    private fun sanitizeName(raw: String): String {
        val cleaned = raw.replace(Regex("[^A-Za-z0-9_=+.-]"), "_").take(15)
        return if (cleaned.isEmpty() || Tunnel.isNameInvalid(cleaned)) "sitr" else cleaned
    }
}

class WgTunnel(
    private val tunnelName: String,
    private val listener: (Tunnel.State) -> Unit,
) : Tunnel {
    override fun getName(): String = tunnelName

    override fun onStateChange(state: Tunnel.State) {
        listener(state)
    }
}
