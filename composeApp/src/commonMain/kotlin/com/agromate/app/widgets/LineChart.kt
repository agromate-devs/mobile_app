package com.agromate.app.widgets

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.Stroke

@Composable
fun LineChart(
    values: List<Float>,
    color: Color,
    labels: Map<Int, String>,
    modifier: Modifier = Modifier.fillMaxSize(),
) {
    if (values.size < 2) return

    Canvas(modifier = modifier) {
        val width = size.width
        val height = size.height
        val chartHeight = height * 0.8f

        val minVal = values.min()
        val maxVal = values.max()
        val range = if (maxVal == minVal) 1f else maxVal - minVal

        fun xFor(index: Int) = index.toFloat() / (values.size - 1) * width
        fun yFor(value: Float) = chartHeight - ((value - minVal) / range) * chartHeight

        // Draw fill
        val fillPath = Path()
        fillPath.moveTo(xFor(0), yFor(values[0]))
        for (i in 1 until values.size) {
            val x0 = xFor(i - 1); val y0 = yFor(values[i - 1])
            val x1 = xFor(i); val y1 = yFor(values[i])
            val cpx = (x0 + x1) / 2
            fillPath.cubicTo(cpx, y0, cpx, y1, x1, y1)
        }
        fillPath.lineTo(xFor(values.size - 1), chartHeight)
        fillPath.lineTo(xFor(0), chartHeight)
        fillPath.close()
        drawPath(fillPath, color = color.copy(alpha = 0.3f))

        // Draw line
        val linePath = Path()
        linePath.moveTo(xFor(0), yFor(values[0]))
        for (i in 1 until values.size) {
            val x0 = xFor(i - 1); val y0 = yFor(values[i - 1])
            val x1 = xFor(i); val y1 = yFor(values[i])
            val cpx = (x0 + x1) / 2
            linePath.cubicTo(cpx, y0, cpx, y1, x1, y1)
        }
        drawPath(linePath, color = color, style = Stroke(width = 2.5f, cap = StrokeCap.Round))

        // Draw dots
        values.forEachIndexed { i, v ->
            drawCircle(color = color, radius = 4f, center = Offset(xFor(i), yFor(v)))
        }
    }
}
