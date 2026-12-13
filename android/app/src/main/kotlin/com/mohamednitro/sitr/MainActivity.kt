package com.mohamednitro.sitr

import android.app.Activity
import android.content.Intent
import android.net.VpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var controller: VpnController? = null
    private var pendingPermission: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val vpn = VpnController(applicationContext)
        controller = vpn

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sitr/vpn")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "prepare" -> requestVpnPermission(result)
                    "up" -> vpn.up(
                        call.argument<String>("name") ?: "sitr",
                        call.argument<String>("config") ?: "",
                        result,
                    )
                    "down" -> vpn.down(result)
                    "status" -> vpn.status(result)
                    "version" -> result.success(vpn.version())
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "sitr/vpn/events")
            .setStreamHandler(vpn)
    }

    /** VpnService.prepare returns null when consent was already given for this app. */
    private fun requestVpnPermission(result: MethodChannel.Result) {
        val intent: Intent? = VpnService.prepare(this)
        if (intent == null) {
            result.success(true)
            return
        }
        pendingPermission?.success(false)
        pendingPermission = result
        try {
            startActivityForResult(intent, VPN_REQUEST_CODE)
        } catch (e: Exception) {
            pendingPermission = null
            result.success(false)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == VPN_REQUEST_CODE) {
            pendingPermission?.success(resultCode == Activity.RESULT_OK)
            pendingPermission = null
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    companion object {
        private const val VPN_REQUEST_CODE = 0x51
    }
}
