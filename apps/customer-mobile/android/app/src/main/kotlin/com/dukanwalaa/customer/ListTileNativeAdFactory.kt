package com.dukanwalaa.customer

import android.content.Context
import android.view.LayoutInflater
import android.view.View
import android.widget.Button
import android.widget.ImageView
import android.widget.RatingBar
import android.widget.TextView
import com.google.android.gms.ads.nativead.AdChoicesView
import com.google.android.gms.ads.nativead.MediaView
import com.google.android.gms.ads.nativead.NativeAd
import com.google.android.gms.ads.nativead.NativeAdView
import io.flutter.plugins.googlemobileads.GoogleMobileAdsPlugin

class ListTileNativeAdFactory(private val context: Context) :
    GoogleMobileAdsPlugin.NativeAdFactory {

    override fun createNativeAd(
        nativeAd: NativeAd,
        customOptions: MutableMap<String, Any>?
    ): NativeAdView {

        val nativeAdView = LayoutInflater.from(context)
            .inflate(R.layout.native_ad_layout, null) as NativeAdView

        // Initialize all views first
        with(nativeAdView) {
            // Text Views
            headlineView = findViewById(R.id.ad_headline)
            bodyView = findViewById(R.id.ad_body)
            advertiserView = findViewById(R.id.ad_advertiser)

            // Interactive Elements
            callToActionView = findViewById(R.id.ad_call_to_action)
            iconView = findViewById(R.id.ad_icon)
            starRatingView = findViewById(R.id.ad_stars)
            mediaView = findViewById(R.id.ad_media)
            adChoicesView = findViewById(R.id.ad_choices)
        }

        // Populate headline
        (nativeAdView.headlineView as? TextView)?.text = nativeAd.headline ?: ""

        // Handle body text with proper line breaks
        nativeAd.body?.let { body ->
            (nativeAdView.bodyView as? TextView)?.apply {
                text = body.replace(", ", "\n")
                visibility = View.VISIBLE
            }
        } ?: run {
            nativeAdView.bodyView?.visibility = View.GONE
        }

        // Call-to-Action with safety checks
        (nativeAdView.callToActionView as? Button)?.apply {
            text = nativeAd.callToAction ?: ""
            visibility = if (nativeAd.callToAction.isNullOrEmpty()) View.GONE else View.VISIBLE
        }

        // Icon handling
        (nativeAdView.iconView as? ImageView)?.apply {
            nativeAd.icon?.drawable?.let {
                setImageDrawable(it)
                visibility = View.VISIBLE
            } ?: run {
                visibility = View.GONE
            }
        }

        // Advertiser information
        (nativeAdView.advertiserView as? TextView)?.apply {
            text = nativeAd.advertiser ?: ""
            visibility = if (nativeAd.advertiser.isNullOrEmpty()) View.GONE else View.VISIBLE
        }

        // Star rating handling
        (nativeAdView.starRatingView as? RatingBar)?.apply {
            nativeAd.starRating?.let {
                rating = it.toFloat()
                visibility = View.VISIBLE
            } ?: run {
                visibility = View.GONE
            }
        }

        // Media content handling
        nativeAdView.mediaView?.apply {
            // Reset visibility states for each new ad
            nativeAdView.bodyView?.visibility = View.VISIBLE
            nativeAdView.iconView?.visibility = View.VISIBLE
            nativeAdView.advertiserView?.visibility = View.VISIBLE
            nativeAdView.headlineView?.visibility = View.VISIBLE

            visibility = when {
                nativeAd.mediaContent?.hasVideoContent() == true -> {
                    // Hide secondary elements for video focus
//                    nativeAdView.bodyView?.visibility = View.GONE
//                    nativeAdView.iconView?.visibility = View.GONE
//                    nativeAdView.advertiserView?.visibility = View.GONE
//                    nativeAdView.headlineView?.visibility = View.GONE
                    View.VISIBLE
                }
                nativeAd.mediaContent?.mainImage != null -> {
                    // Keep all elements visible for image ads
                    View.VISIBLE
                }
                else -> {
                    // No media content - adjust layout accordingly
                    View.GONE
                }
            }
        }

        // Ad Choices mandatory handling
        (nativeAdView.adChoicesView as? AdChoicesView)?.apply {
            visibility = if (nativeAd.adChoicesInfo != null) View.VISIBLE else View.GONE
        }

        // Associate the native ad
        nativeAdView.setNativeAd(nativeAd)

        return nativeAdView
    }
}