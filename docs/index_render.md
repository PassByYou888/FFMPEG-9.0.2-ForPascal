# API index for `<core-lib>`\Render

### Z.Agg.AlphaMaskUnpacked8.pas
- unit: Z.Agg.AlphaMaskUnpacked8
- uses: Z.Agg.Basics, Z.Agg.RenderingBuffer
- types: TAggFuncMaskCalculate, TAggCustomAlphaMask, TAggAlphaMaskUnpacked8, TAggAlphaMaskGray8, TAggAlphaMaskRgb24Red, TAggAlphaMaskRgb24Green, TAggAlphaMaskRgb24Blue, TAggAlphaMaskBgr24Red, TAggAlphaMaskBgr24Green, TAggAlphaMaskBgr24Blue, TAggAlphaMaskRgba32Red, TAggAlphaMaskRgba32Green, TAggAlphaMaskRgba32Blue, TAggAlphaMaskRgba32Alpha, TAggAlphaMaskArgb32Red, TAggAlphaMaskArgb32Green, TAggAlphaMaskArgb32Blue, TAggAlphaMaskArgb32Alpha, TAggAlphaMaskBgra32Red, TAggAlphaMaskBgra32Green, TAggAlphaMaskBgra32Blue, TAggAlphaMaskBgra32Alpha, TAggAlphaMaskAbgr32Red, TAggAlphaMaskAbgr32Green, TAggAlphaMaskAbgr32Blue, TAggAlphaMaskAbgr32Alpha, TAggAlphaMaskRgb24Gray, TAggAlphaMaskBgr24Gray, TAggAlphaMaskRgba32Gray, TAggAlphaMaskArgb32Gray, TAggAlphaMaskBgra32Gray, TAggAlphaMaskAbgr32Gray, TAggAlphaMaskNoClipUnpack8, TAggAlphaMaskNoClipGray8, TAggAlphaMaskNoClipRgb24Red, TAggAlphaMaskNoClipRgb24Green, TAggAlphaMaskNoClipRgb24Blue, TAggAlphaMaskNoClipBgr24Red, TAggAlphaMaskNoClipBgr24Green, TAggAlphaMaskNoClipBgr24Blue, TAggAlphaMaskNoClipRgba32Red, TAggAlphaMaskNoClipRgba32Green, TAggAlphaMaskNoClipRgba32Blue, TAggAlphaMaskNoClipRgba32Alpha, TAggAlphaMaskNoClipArgb32Red, TAggAlphaMaskNoClipArgb32Green, TAggAlphaMaskNoClipArgb32Blue, TAggAlphaMaskNoClipArgb32Alpha, TAggAlphaMaskNoClipBgra32Red, TAggAlphaMaskNoClipBgra32Green, TAggAlphaMaskNoClipBgra32Blue, TAggAlphaMaskNoClipBgra32Alpha, TAggAlphaMaskNoClipAbgr32Red, TAggAlphaMaskNoClipAbgr32Green, TAggAlphaMaskNoClipAbgr32Blue, TAggAlphaMaskNoClipAbgr32Alpha, TAggAlphaMaskNoClipRgb24Gray, TAggAlphaMaskNoClipBgr24Gray, TAggAlphaMaskNoClipRgba32Gray, TAggAlphaMaskNoClipArgb32Gray, TAggAlphaMaskNoClipBgra32Gray, TAggAlphaMaskNoClipAbgr32Gray
- routines: Attach, MaskFunction, Pixel, CombinePixel, FillHSpan, CombineHSpan, FillVSpan, CombineVSpan, Create, OneComponentMaskUnpacked8, RgbToGrayMaskUnpacked8_012, RgbToGrayMaskUnpacked8_210
### Z.Agg.Arc.pas
- unit: Z.Agg.Arc
- uses: Math, Z.Agg.Math, Z.Agg.Basics, Z.Agg.VertexSource
- types: TAggArc
- routines: SetApproximationScale, Normalize, Create, Init, Rewind, Vertex
### Z.Agg.Array_LIB.pas
- unit: Z.Agg.Array_LIB
- uses: Z.Agg.Basics
- types: TAggFuncLess, TAggFuncEqual, TAggCustomArray, TAggRangeAdaptor, TAggPodArrayAdaptor, TAggPodAutoArray, TAggPodArray, TAggPodVector, TAggPodDeque, TAggPodBVector, TAggPodAlloc, TAggPodAllocator
- routines: GetSize, GetEntry, ArrayOperator, at, Create, Destroy, Allocate, Resize, Capacity, Zero, Add, Data, GetDataPointer, FreeBlocks, Clear, RemoveAll, RemoveLast, ModifyLast, CutAt, AssignOperator, Curr, Prev, Next, Last, AllocateContinuousBlock, AllocateBlock, QuickSort, RemoveDuplicates, IntLess, IntGreater, CardinalLess, CardinalGreater
### Z.Agg.ArrowHead.pas
- unit: Z.Agg.ArrowHead
- uses: Z.Agg.Basics, Z.Agg.VertexSource
- types: TAggArrowHead
- routines: Create, Head, NoHead, Tail, NoTail, SetHead, SetTail, Rewind, Vertex
### Z.Agg.Basics.pas
- unit: Z.Agg.Basics
- types: Int8, Int8u, Int16, Int16u, Int32, Int32u, Int64u, TCover, TInt8uArray2, TAggBytes, TInt16uAccess, TInt32Access, TInt32Int8uAccess, TInt32uAccess, TInt64uAccess, PtrComp, TNativePointer, TDoubleArray2, TDoubleArray4, TDoubleArray8, TDoubleArray42, TDoubleMatrix4x4, TDoubleMatrix8x1, TDoubleMatrix8x8, TDoubleMatrix2x6, TAggGamma, TAggFillingRule, TAggLineCap, TAggLineJoin, TAggInnerJoin, TPointDouble, TPointInteger, TRectInteger, TRectDouble, TQuadDouble, TVertex, TCardinalList
- routines: GetDir, GetInv, GetWidth, GetHeight, Create, Normalize, Clip, IsValid, GetCenterX, GetCenterY, GetItem, AggGetMem, AggFreeMem, Deg2Rad, Rad2Deg, IntersectRectangles, IntersectRectanglesDouble, UniteRectangles, UniteRectanglesDouble, IsVertex, IsDrawing, IsStop, IsMove, IsLineTo, IsMoveTo, IsCurve, IsCurve3, IsCurve4, IsEndPoly, IsClose, IsNextPoly, IsClockwise, IsCounterClockwise, IsOriented, IsClosed, GetCloseFlag, ClearOrientation, GetOrientation, SetOrientation, SwapPointers, IntToDouble, RandomMinMax, RectInteger, RectDouble, PointInteger, PointDouble, PointIntegerOffset, PointDoubleOffset, PointIntegerScale, PointDoubleScale, QuadDouble, Srand_, Rand_, Srand, Rand, EnsureRange, UnsignedRound, IntegerRound, SaturationIntegerRound, ShrInt8, ShrInt16, ShrInt32, Fill32Bit
### Z.Agg.BezierArc.pas
- unit: Z.Agg.BezierArc
- uses: Math, Z.Agg.Math, Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.TransAffine
- types: TAggBezierArc, TAggBezierArcSvg
- routines: GetVertices, GetNumVertices, Init, Create, Rewind, Vertex, ArcToBezier
### Z.Agg.BitsetIterator.pas
- unit: Z.Agg.BitsetIterator
- uses: Z.Agg.Basics
- types: TAggBitsetIterator
- routines: GetBit, Create, IncOperator
### Z.Agg.Blur.pas
- unit: Z.Agg.Blur
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.Color32, Z.Agg.PixelFormat, Z.Agg.PixelFormatTransposer
- types: TAggStackBlur, TAggRecursiveBlur
- routines: BlurX, BlurY, Create, Destroy, Blur, StackBlurGray8, StackBlurRgb24, StackBlurRgba32
### Z.Agg.BoundingRect.pas
- unit: Z.Agg.BoundingRect
- uses: Z.Agg.Basics, Z.Agg.VertexSource
- routines: BoundingRect, BoundingRectVertexSource, BoundingRectInteger, BoundingRectSingle, BoundingRectAllPaths
### Z.Agg.BSpline.pas
- unit: Z.Agg.BSpline
- uses: Z.Agg.Basics
- types: TAggBSpline
- routines: BSearch, ExtrapolationLeft, ExtrapolationRight, Interpolation, Create, Destroy, Init, AddPoint, Prepare, Get, GetStateful
### Z.Agg.ClipLiangBarsky.pas
- unit: Z.Agg.ClipLiangBarsky
- uses: Z.Agg.Basics
- routines: ClippingFlagsInteger, ClippingFlagsDouble, ClippingFlagsXInteger, ClippingFlagsXDouble, ClippingFlagsYInteger, ClippingFlagsYDouble, ClipLiangBarskyInteger, ClipLiangBarskyDouble
### Z.Agg.Color32.pas
- unit: Z.Agg.Color32
- uses: Math, Z.Agg.Basics, Z.Core
- types: TAggOrderRGB, TAggOrderBGR, TAggOrderRGBA, TAggOrderBGRA, TAggOrderARGB, TAggOrderABGR, TAggOrder, TAggPackedRgba8, TAggRgba8, TAggColor
- routines: Initialize, NoColor, Random, Black, White, Gradient, GetOpacity, GetBlue, GetGreen, GetRed, SetOpacity, SetBlue, SetGreen, SetRed, CalculateValue, FromRgba8, FromValueInteger, FromRgbaInteger, FromRgbInteger, FromRgbaDouble, FromWaveLength, Gradient8, Add, Clear, PreMultiply, ApplyGammaDir, Rgb8Packed, HueSaturationLuminanceToRgb8, RandomRgba8
### Z.Agg.ColorConversion.pas
- unit: Z.Agg.ColorConversion
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.RenderingBuffer
- types: CopyRow
- routines: ColorConversion, ColorConversionGray8ToBgr24, ColorConversionGray8ToRgb24, ColorConversionRgb565ToRgb555, ColorConversionBgr24ToRgb24, ColorConversionBgr24ToBgr24, ColorConversionBgr24ToBgra32, ColorConversionRgb24ToBgr24, ColorConversionRgb24ToBgra32, ColorConversionBgra32ToArgb32, ColorConversionAbgr32ToArgb32, ColorConversionAbgr32ToBgra32, ColorConversionRgba32ToArgb32, ColorConversionRgba32ToBgra32, ColorConversionArgb32ToBgra32
### Z.Agg.Control.pas
- unit: Z.Agg.Control
- uses: Z.Agg.Basics, Z.Agg.TransAffine, Z.Agg.RasterizerScanLine, Z.Agg.Scanline, Z.Agg.RendererScanLine, Z.Agg.RenderScanlines, Z.Agg.VertexSource, Z.Agg.Color32
- types: TAggCustomAggControl
- routines: GetScale, GetColorPointer, Create, Destroy, SetClipBox, InRect, OnMouseButtonDown, OnMouseButtonUp, OnMouseMove, OnArrowKeys, Transform, TransformXY, InverseTransformXY, NoTransform, RenderControl
### Z.Agg.ConvAdaptorVcgen.pas
- unit: Z.Agg.ConvAdaptorVcgen
- uses: Z.Agg.Basics, Z.Agg.VertexSource
- types: TAggNullMarkers, TAggInternalStatus, TAggConvAdaptorVcgen
- routines: SetMarkers, Create, RemoveAll, AddVertex, PrepareSource, Rewind, Vertex, GetMarkers, SetSource, Destroy
### Z.Agg.ConvAdaptorVpgen.pas
- unit: Z.Agg.ConvAdaptorVpgen
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VpGen, Z.Agg.VpGenSegmentator
- types: TAggConvAdaptorVpgen, TAggConvAdaptorVpgenSegmentator
- routines: Create, SetSource, Rewind, GetVpgenSegmentator, Vertex
### Z.Agg.ConvBSpline.pas
- unit: Z.Agg.ConvBSpline
- uses: Z.Agg.Basics, Z.Agg.VcgenBSpline, Z.Agg.ConvAdaptorVcgen, Z.Agg.VertexSource
- types: TAggConvBSpline
- routines: SetInterpolationStep, GetInterpolationStep, Create, Destroy
### Z.Agg.ConvClipPolygon.pas
- unit: Z.Agg.ConvClipPolygon
- uses: Z.Agg.Basics, Z.Agg.ConvAdaptorVpgen, Z.Agg.VpGenClipPolygon, Z.Agg.VertexSource
- types: TAggConvClipPolygon
- routines: GetX1, GetY1, GetX2, GetY2, Create, Destroy, SetClipBox
### Z.Agg.ConvClipPolyline.pas
- unit: Z.Agg.ConvClipPolyline
- uses: Z.Agg.Basics, Z.Agg.ConvAdaptorVpgen, Z.Agg.VpGenClipPolyline, Z.Agg.VertexSource
- types: TAggConvClipPolyline
- routines: GetX1, GetY1, GetX2, GetY2, Create, Destroy, SetClipBox
### Z.Agg.ConvConcat.pas
- unit: Z.Agg.ConvConcat
- uses: Z.Agg.Basics, Z.Agg.VertexSource
- types: TAggConvConcat
- routines: Create, Rewind, Vertex
### Z.Agg.ConvContour.pas
- unit: Z.Agg.ConvContour
- uses: Z.Agg.Basics, Z.Agg.VcgenContour, Z.Agg.ConvAdaptorVcgen, Z.Agg.VertexSource
- types: TAggConvContour
- routines: SetLineJoin, SetInnerJoin, SetWidth, SetMiterLimit, SetMiterLimitTheta, SetInnerMiterLimit, SetApproximationScale, SetAutoDetectOrientation, GetLineJoin, GetInnerJoin, GetWidth, GetMiterLimit, GetInnerMiterLimit, GetApproximationScale, GetAutoDetectOrientation, Create, Destroy
### Z.Agg.ConvCurve.pas
- unit: Z.Agg.ConvCurve
- uses: Z.Agg.Basics, Z.Agg.Curves, Z.Agg.VertexSource
- types: TAggConvCurve
- routines: SetSource, SetApproximationMethod, GetApproximationMethod, SetApproximationScale, GetApproximationScale, SetAngleTolerance, GetAngleTolerance, SetCuspLimit, GetCuspLimit, Create, Destroy, Reset, Rewind, Vertex
### Z.Agg.ConvDash.pas
- unit: Z.Agg.ConvDash
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.ConvAdaptorVcgen, Z.Agg.VcgenDash
- types: TAggConvDash
- routines: GetDashStart, GetShorten, SetDashStart, SetShorten, Create, Destroy, RemoveAllDashes, AddDash
### Z.Agg.ConvMarker.pas
- unit: Z.Agg.ConvMarker
- uses: Math, Z.Agg.Basics, Z.Agg.TransAffine, Z.Agg.VertexSource
- types: TAggInternalStatus, TAggConvMarker
- routines: Create, Destroy, Rewind, Vertex
### Z.Agg.ConvMarkerAdaptor.pas
- unit: Z.Agg.ConvMarkerAdaptor
- uses: Z.Agg.Basics, Z.Agg.ConvAdaptorVcgen, Z.Agg.VcgenVertexSequence, Z.Agg.VertexSource
- types: TAggConvMarkerAdaptor
- routines: SetShorten, GetShorten, Create, Destroy
### Z.Agg.ConvSegmentator.pas
- unit: Z.Agg.ConvSegmentator
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.ConvAdaptorVpgen, Z.Agg.VpGenSegmentator
- types: TAggConvSegmentator
- routines: SetApproximationScale, GetApproximationScale, Create, Destroy
### Z.Agg.ConvShortenPath.pas
- unit: Z.Agg.ConvShortenPath
- uses: Z.Agg.Basics, Z.Agg.ConvAdaptorVcgen, Z.Agg.VcgenVertexSequence, Z.Agg.VertexSource
- types: TAggConvShortenPath
- routines: SetShorten, GetShorten, Create, Destroy
### Z.Agg.ConvSmoothPoly.pas
- unit: Z.Agg.ConvSmoothPoly
- uses: Z.Agg.Basics, Z.Agg.VcgenSmoothPoly1, Z.Agg.ConvAdaptorVcgen, Z.Agg.ConvCurve, Z.Agg.VertexSource
- types: TAggConvSmoothPoly, TAggConvSmoothPolyCurve
- routines: SetSmoothValue, GetSmoothValue, Create, Destroy
### Z.Agg.ConvStroke.pas
- unit: Z.Agg.ConvStroke
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VcgenStroke, Z.Agg.ConvAdaptorVcgen
- types: TAggConvStroke, TAggConvStrokeMath
- routines: SetLineCap, SetLineJoin, SetInnerJoin, GetLineCap, GetLineJoin, GetInnerJoin, SetWidth, SetMiterLimit, SetMiterLimitTheta, SetInnerMiterLimit, SetApproximationScale, GetWidth, GetMiterLimit, GetInnerMiterLimit, GetApproximationScale, SetShorten, GetShorten, Create, Destroy
### Z.Agg.ConvTransform.pas
- unit: Z.Agg.ConvTransform
- uses: Z.Agg.Basics, Z.Agg.TransAffine, Z.Agg.VertexSource
- types: TAggConvTransform
- routines: GetPathID, GetPathCount, Create, Rewind, Vertex
### Z.Agg.Curves.pas
- unit: Z.Agg.Curves
- uses: Math, Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.VertexSource
- types: TAggCurveApproximationMethod, TAggCurve3PointArray, TAggCurve4PointArray, TAggCurve3Points, TAggCurve4Points, TAggCustomCurve, TAggCurve3Inc, TAggCurve3Div, TAggCurve4Inc, TAggCurve4Div, TAggCurve3, TAggCurve4
- routines: Init, SetApproximationScale, GetApproximationScale, SetAngleTolerance, GetAngleTolerance, SetCuspLimit, GetCuspLimit, SetApproximationMethod, GetApproximationMethod, Reset, Init3, Init4, Create, Rewind, Vertex, Destroy, Bezier, RecursiveBezier, CatromToBezier, UbSplineToBezier, HermiteToBezier
### Z.Agg.DdaLine.pas
- unit: Z.Agg.DdaLine
- uses: Z.Agg.Basics
- types: TAggDdaLineInterpolator, TAggDda2LineInterpolator, TAggLineBresenhamInterpolator
- routines: GetY, Initialize, PlusOperator, MinusOperator, IncOperator, DecOperator, AdjustForward, AdjustBackward, GetX2, GetY2, GetX2HighResolution, GetY2HighResolution, LineLowResolution, inc, HStep, Vstep
### Z.Agg.Ellipse.pas
- unit: Z.Agg.Ellipse
- uses: Math, Z.Agg.Math, Z.Agg.Basics, Z.Agg.VertexSource
- types: TAggCustomEllipse, TAggCircle, TAggEllipse
- routines: SetApproximationScale, CalculateNumSteps, GetPathID, Create, Rewind, Initialize, Vertex
### Z.Agg.EllipseBresenham.pas
- unit: Z.Agg.EllipseBresenham
- uses: Z.Agg.Basics
- types: TAggEllipseBresenhamInterpolator
- routines: Initialize, IncOperator
### Z.Agg.GammaFunctions.pas
- unit: Z.Agg.GammaFunctions
- uses: Math, Z.Agg.Basics, Z.Agg.VertexSource
- types: TAggGammaNone, TAggGammaPower, TAggGammaThreshold, TAggGammaLinear, TAggGammaMultiply
- routines: Create, FuncOperatorGamma, SetStartEnd
### Z.Agg.GammaLUT.pas
- unit: Z.Agg.GammaLUT
- uses: Math, Z.Agg.Basics, Z.Agg.PixelFormat
- types: TCustomAggGammaLUT, TAggGammaLUT, TAggGammaLUT8
- routines: SetGamma, GammaChanged, GetDir, GetInv, Create, Destroy
### Z.Agg.GradientLut.pas
- unit: Z.Agg.GradientLut
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.DdaLine, Z.Agg.Color32
- types: TAggGradientLut
- routines: GetSize, GetEntry, ArrayOperator, Create, Destroy, RemoveAll, AddColor, BuildLut
### Z.Agg.ImageFilters.pas
- unit: Z.Agg.ImageFilters
- uses: Math, Z.Agg.Basics, Z.Agg.Math
- types: TAggCustomImageFilter, TAggImageFilterLUT, TAggImageFilter, TAggImageFilterBilinear, TAggImageFilterHanning, TAggImageFilterHamming, TAggImageFilterHermite, TAggImageFilterQuadric, TAggImageFilterBicubic, TAggImageFilterKaiser, TAggImageFilterCatrom, TAggImageFilterMitchell, TAggImageFilterSpline16, TAggImageFilterSpline36, TAggImageFilterGaussian, TAggImageFilterBessel, TAggImageFilterSinc, TAggImageFilterLanczos, TAggImageFilterBlackman, TAggImageFilterSinc36, TAggImageFilterSinc64, TAggImageFilterSinc100, TAggImageFilterSinc144, TAggImageFilterSinc196, TAggImageFilterSinc256, TAggImageFilterLanczos36, TAggImageFilterLanczos64, TAggImageFilterLanczos100, TAggImageFilterLanczos144, TAggImageFilterLanczos196, TAggImageFilterLanczos256, TAggImageFilterBlackman36, TAggImageFilterBlackman64, TAggImageFilterBlackman100, TAggImageFilterBlackman144, TAggImageFilterBlackman196, TAggImageFilterBlackman256
- routines: GetRadius, SetRadius, Create, CalculateWeight, ReallocLut, GetDiameter, GetStart, Normalize, Destroy, Calculate, WeightArray, Pow3, Bessel_i0
### Z.Agg.LineAABasics.pas
- unit: Z.Agg.LineAABasics
- uses: Z.Agg.Basics
- types: TAggLineParameters
- routines: Initialize, OrthogonalQuadrant, DiagonalQuadrant, SameOrthogonalQuadrant, SameDiagonalQuadrant, LineMedResolution, LineHighResolution, LineDoubleHighResolution, LineCoord, Bisectrix, FixDegenerateBisectrixStart, FixDegenerateBisectrixEnd
### Z.Agg.Math.pas
- unit: Z.Agg.Math
- uses: Math, Z.Agg.Basics, Z.Agg.VertexSequence
- types: TAggPolyXY, TAggStorageXY
- routines: CalculatePointLocation, PointInTriangle, CalculateDistance, CalculateLinePointDistance, CalculateIntersection, IntersectionExists, CalculateOrthogonal, DilateTriangle, CalculateTriangleArea, CalculatePolygonArea, CalculatePolygonAreaVertexSequence, FastSqrt, Besj, CrossProduct, Hypot, SinCos, SinCosScale
### Z.Agg.MathStroke.pas
- unit: Z.Agg.MathStroke
- uses: Math, Z.Agg.Basics, Z.Agg.Math, Z.Agg.VertexSequence, Z.Agg.Array_LIB
- types: TAggMathStroke
- routines: GetWidth, SetApproximationScale, SetInnerJoin, SetInnerMiterLimit, SetLineCap, SetLineJoin, SetMiterLimit, SetWidth, Create, CalculateArc, CalculateMiter, CalculateCap, CalculateJoin, SetMiterLimitTheta, AddVertex, StrokeCalcArc, StrokeCalcMiter, StrokeCalcCap, StrokeCalcJoin
### Z.Agg.pas
- unit: Z.Agg
- uses: Math, Z.Agg.Basics, Z.Agg.Math, Z.Agg.Array_LIB, Z.Agg.TransAffine, Z.Agg.TransViewport, Z.Agg.PathStorage, Z.Agg.ConvStroke, Z.Agg.ConvDash, Z.Agg.ConvTransform, Z.Agg.ConvCurve, Z.Agg.RenderingBuffer, Z.Agg.RendererBase, Z.Agg.RendererScanLine, Z.Agg.SpanGradient, Z.Agg.SpanImageFilterRgba, Z.Agg.SpanImageResampleRgba, Z.Agg.SpanConverter, Z.Agg.SpanInterpolatorLinear, Z.Agg.SpanAllocator, Z.Agg.RasterizerScanLineAA, Z.Agg.GammaFunctions, Z.Agg.ScanlineUnpacked, Z.Agg.Arc, Z.Agg.BezierArc, Z.Agg.RoundedRect, Z.Agg.PixelFormat, Z.Agg.PixelFormatRgba, Z.Agg.Color32, Z.Agg.MathStroke, Z.Agg.ImageFilters, Z.Agg.VertexSource, Z.Agg.RenderScanlines, Z.Agg.AlphaMaskUnpacked8, Z.Agg.ArrowHead, Z.Agg.BitsetIterator, Z.Agg.Blur, Z.Agg.BoundingRect, Z.Agg.BSpline, Z.Agg.ClipLiangBarsky, Z.Agg.ColorConversion, Z.Agg.Control, Z.Agg.ConvAdaptorVcgen, Z.Agg.ConvAdaptorVpgen, Z.Agg.ConvBSpline, Z.Agg.ConvClipPolygon, Z.Agg.ConvClipPolyline, Z.Agg.ConvConcat, Z.Agg.ConvContour, Z.Agg.ConvMarker, Z.Agg.ConvMarkerAdaptor, Z.Agg.ConvSegmentator, Z.Agg.ConvShortenPath, Z.Agg.ConvSmoothPoly, Z.Agg.Curves, Z.Agg.DdaLine, Z.Agg.Ellipse, Z.Agg.EllipseBresenham, Z.Agg.GammaLUT, Z.Agg.GradientLut, Z.Agg.LineAABasics, Z.Agg.PathStorageInteger, Z.Agg.PatternFiltersRgba, Z.Agg.PixelFormatAlphaMaskAdaptor, Z.Agg.PixelFormatGray, Z.Agg.PixelFormatRgb, Z.Agg.PixelFormatRgbPacked, Z.Agg.PixelFormatTransposer, Z.Agg.QuadratureOscillator, Z.Agg.RasterizerCellsAA, Z.Agg.RasterizerCompoundAA, Z.Agg.RasterizerOutline, Z.Agg.RasterizerOutlineAA, Z.Agg.RasterizerScanLine, Z.Agg.RasterizerScanlineClip, Z.Agg.RendererMarkers, Z.Agg.RendererMultiClip, Z.Agg.RendererOutlineAA, Z.Agg.RendererOutlineImage, Z.Agg.RendererPrimitives, Z.Agg.RenderingBufferDynaRow, Z.Agg.Scanline, Z.Agg.ScanlineBin, Z.Agg.ScanlineBooleanAlgebra, Z.Agg.ScanlinePacked, Z.Agg.ScanlineStorageAA, Z.Agg.ScanlineStorageBin, Z.Agg.ShortenPath, Z.Agg.SimulEq, Z.Agg.SpanGenerator, Z.Agg.SpanGouraud, Z.Agg.SpanGouraudGray, Z.Agg.SpanGouraudRgba, Z.Agg.SpanGradientAlpha, Z.Agg.SpanGradientContour, Z.Agg.SpanGradientImage, Z.Agg.SpanImageFilter, Z.Agg.SpanImageFilterGray, Z.Agg.SpanImageFilterRgb, Z.Agg.SpanImageResample, Z.Agg.SpanImageResampleGray, Z.Agg.SpanImageResampleRgb, Z.Agg.SpanInterpolatorAdaptor, Z.Agg.SpanInterpolatorPerspective, Z.Agg.SpanInterpolatorTrans, Z.Agg.SpanPattern, Z.Agg.SpanPatternFilterGray, Z.Agg.SpanPatternFilterRgb, Z.Agg.SpanPatternFilterRgba, Z.Agg.SpanPatternResampleGray, Z.Agg.SpanPatternResampleRgb, Z.Agg.SpanPatternResampleRgba, Z.Agg.SpanPatternRgb, Z.Agg.SpanPatternRgba, Z.Agg.SpanSolid, Z.Agg.SpanSubdivAdaptor, Z.Agg.Spiral, Z.Agg.TransBilinear, Z.Agg.TransDoublePath, Z.Agg.TransPerspective, Z.Agg.TransSinglePath, Z.Agg.TransWarpMagnifier, Z.Agg.VcgenBSpline, Z.Agg.VcgenContour, Z.Agg.VcgenDash, Z.Agg.VcgenMarkersTerm, Z.Agg.VcgenSmoothPoly1, Z.Agg.VcgenStroke, Z.Agg.VcgenVertexSequence, Z.Agg.VertexSequence, Z.Agg.VpGen, Z.Agg.VpGenClipPolygon, Z.Agg.VpGenClipPolyline, Z.Agg.VpGenSegmentator
- types: TAggPixelFormat, TAggColorRgba8, TAggGradient, TAggDirection, TAggDrawPathFlag, TAggViewportOption, TAggImageFilterType, TAggImageResample, TAggTransformations, TAgg2DImage, TAgg2DRasterizerGamma, TAgg2D, TAggSpanConvImageBlend
- routines: GetWidth, GetHeight, GetScanLine, Create, Destroy, Attach, PreMultiply, DeMultiply, FuncOperatorGamma, Render, AddLine, AddEllipse, RenderImage, SetImageFilter, SetImageResample, SetLineCap, SetLineJoin, SetFillEvenOdd, SetBlendMode, SetImageBlendMode, SetFillColor, SetLineColor, SetImageBlendColor, SetMasterAlpha, SetAntiAliasGamma, SetLineWidth, GetRow, UpdateApproximationScale, UpdateRasterizerGamma, ClipBox, ClearAll, ClearClipBox, WorldToScreen, ScreenToWorld, AlignPoint, InBox, NoFill, NoLine, FillLinearGradient, LineLinearGradient, FillRadialGradient, LineRadialGradient, RemoveAllDashes, AddDash, GetTransformations, SetTransformations, ResetTransformations, Affine, Rotate, Scale, Skew, Translate, Parallelogram, viewport, Line, Triangle, Rectangle, RoundedRect, Ellipse, Circle, Arc, Star, Curve, Polygon, Polyline, ResetPath, MoveTo, MoveRel, LineTo, LineRel, HorizontalLineTo, HorizontalLineRel, VerticalLineTo, VerticalLineRel, ArcTo, ArcRel, QuadricCurveTo, QuadricCurveRel, CubicCurveTo, CubicCurveRel, ClosePolygon, DrawPath, DrawPathNoTransform, TransformImage, TransformImagePath, BlendImage, CopyImage, Convert, OperatorIsEqual, OperatorIsNotEqual, Agg2DRendererRender, Agg2DRendererRenderImage
### Z.Agg.PathStorage.pas
- unit: Z.Agg.PathStorage
- uses: Z.Agg.Basics, Z.Agg.Math, Z.Agg.BezierArc, Z.Agg.VertexSource, Z.Agg.TransAffine
- types: TAggPathStorage, TAggPathStorageVertexSource
- routines: Create, Rewind, Vertex, AllocateBlock, StoragePtrs, PerceivePolygonOrientation, GetCommand, SetCommand, Destroy, RemoveAll, LastVertex, PrevVertex, LastX, LastY, RelativeToAbsolute, MoveTo, MoveRelative, LineTo, LineRelative, HorizontalLineTo, HorizontalLineRelative, VerticalLineTo, VerticalLineRelative, ArcTo, ArcRelative, Curve3, Curve3Relative, Curve4, Curve4Relative, EndPoly, ClosePolygon, AddPoly, AddPath, StartNewPath, CopyFrom, SetVertex, ArrangePolygonOrientation, ArrangeOrientations, ArrangeOrientationsAllPaths, FlipX, FlipY, AddVertex, ModifyVertex, Transform, TransformAllPaths, ConcatPath, InvertPolygon
### Z.Agg.PathStorageInteger.pas
- unit: Z.Agg.PathStorageInteger
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.VertexSource
- types: TAggVertexInt16, TAggVertexInt32, TAggCustomPathStorageInteger, TAggPathStorageInt16, TAggPathStorageInt32, TAggCustomSerializedIntegerPathAdaptor, TAggSerializedInt16PathAdaptor, TAggSerializedInt32PathAdaptor
- routines: Initialize, Vertex, MoveTo, LineTo, Curve3To, Curve4To, SetVertex, ClosePolygon, Create, Destroy, RemoveAll, Size, ByteSize, Serialize, Rewind, GetBoundingRect, Init, GetPathCount
### Z.Agg.PatternFiltersRgba.pas
- unit: Z.Agg.PatternFiltersRgba
- uses: Z.Agg.Basics, Z.Agg.LineAABasics, Z.Agg.Color32
- types: TAggPatternFilter, TAggPatternFilterNN, TAggPatternFilterBilinearRgba, TAggPatternFilterBilinearGray8
- routines: Dilation, PixelLowResolution, PixelHighResolution
### Z.Agg.PixelFormat.pas
- unit: Z.Agg.PixelFormat
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.RenderingBuffer
- types: TAggPixelFormatProcessor, TAggBlendMode, TAggFuncBlender, TAggFuncBlendPix, TAggFuncCopyPixel, TAggFuncBlendPixel, TAggFuncPixel, TAggFuncRow, TAggFuncCopyHorizontalLine, TAggFuncCopyVerticalLine, TAggFuncBlendHorizontalLine, TAggFuncBlendVerticalLine, TAggFuncBlendSolidHorizontalSpan, TAggFuncBlendsolidVerticalSpan, TAggFuncCopyColorHorizontalSpan, TAggFuncCopyColorVerticalSpan, TAggFuncBlendColorHorizontalSpan, TAggFuncBlendColorVerticalSpan, TAggFuncCopyFrom, TAggFuncBlendFrom, TAggFuncBlendFromColor, TAggFuncBlendFromLUT, TAggFuncApplyGamma, TAggFuncForEachPixel, TAggPixelFormatProcessorClass, DefinePixelFormat, DefinePixelFormatGamma, DefinePixelFormatBlender
- routines: GetStride, GetWidth, GetHeight, Create, Attach, GetPixelPointer, GetRowPointer, ApplyGammaDir, ApplyGammaInv, GetRenderingBuffer, PreMultiply, DeMultiply, PixelFormatUndefined
### Z.Agg.PixelFormatAlphaMaskAdaptor.pas
- unit: Z.Agg.PixelFormatAlphaMaskAdaptor
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.RenderingBuffer, Z.Agg.PixelFormat, Z.Agg.AlphaMaskUnpacked8
- types: TAggPixelFormatProcessorAlphaMaskAdaptor
- routines: Create, Destroy, ReallocSpan, IniTAggSpan
### Z.Agg.PixelFormatGray.pas
- unit: Z.Agg.PixelFormatGray
- uses: Z.Agg.Basics, Z.Agg.PixelFormat, Z.Agg.Color32, Z.Agg.RenderingBuffer
- routines: PixelFormatGray8, PixelFormatGray8Bgr24r, PixelFormatGray8Bgr24g, PixelFormatGray8Bgr24b, PixelFormatGray8Pre, PixelFormatGray8PreBgr24r, PixelFormatGray8PreBgr24g, PixelFormatGray8PreBgr24b
### Z.Agg.PixelFormatRgb.pas
- unit: Z.Agg.PixelFormatRgb
- uses: Z.Agg.Basics, Z.Agg.PixelFormat, Z.Agg.Color32, Z.Agg.RenderingBuffer
- routines: PixelFormatBgr24, PixelFormatRgb24, PixelFormatBgr24Pre, PixelFormatRgb24Pre, PixelFormatBgr24Gamma, PixelFormatRgb24Gamma
### Z.Agg.PixelFormatRgba.pas
- unit: Z.Agg.PixelFormatRgba
- uses: Z.Agg.Basics, Z.Agg.PixelFormat, Z.Agg.Color32, Z.Agg.RenderingBuffer
- routines: PixelFormatBgra32, PixelFormatRgba32, PixelFormatArgb32, PixelFormatAbgr32, PixelFormatBgra32Pre, PixelFormatRgba32Pre, PixelFormatArgb32Pre, PixelFormatAbgr32Pre, BlendModeAdaptorRgba, BlendModeAdaptorClipToDestinationRgbaPre, PixelFormatAlphaBlendRgba, PixelFormatCustomBlendRgba
### Z.Agg.PixelFormatRgbPacked.pas
- unit: Z.Agg.PixelFormatRgbPacked
- uses: Z.Agg.Basics, Z.Agg.PixelFormat, Z.Agg.Color32, Z.Agg.RenderingBuffer
- routines: PixelFormatRgb555, PixelFormatRgb565, PixelFormatRgb555Pre, PixelFormatRgb565Pre, PixelFormatRgb555Gamma, PixelFormatRgb565Gamma
### Z.Agg.PixelFormatTransposer.pas
- unit: Z.Agg.PixelFormatTransposer
- uses: Z.Agg.Basics, Z.Agg.PixelFormat, Z.Agg.Color32, Z.Agg.RenderingBuffer
- types: TAggPixelFormatProcessorTransposer
- routines: GetWidth, GetHeight, Create, Attach, PixelFormatTransposer
### Z.Agg.QuadratureOscillator.pas
- unit: Z.Agg.QuadratureOscillator
- uses: Z.Agg.Basics
- types: TAggQuadratureOscillator
- routines: GetPhase, SetPhase, SetFrequency, SetAmplitude, FrequencyChanged, Create, Next, Reset
### Z.Agg.RasterizerCellsAA.pas
- unit: Z.Agg.RasterizerCellsAA
- uses: Z.Agg.Basics, Z.Agg.Math, Z.Agg.Array_LIB, Z.Agg.Scanline
- types: TAggCellStyleAA, TAggSortedY, TAggRasterizerCellsAA, TAggScanLineHitTest
- routines: Initial, Style, NotEqual, SetCurrentCell, AddCurrentCell, RenderHorizontalLine, AllocateBlock, GetMinX, GetMinY, GetMaxX, GetMaxY, Create, Destroy, Reset, Line, SortCells, ScanLineNumCells, ScanLineCells, GetNumSpans, ResetSpans, Finalize, AddCell, AddSpan
### Z.Agg.RasterizerCompoundAA.pas
- unit: Z.Agg.RasterizerCompoundAA
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.RasterizerCellsAA, Z.Agg.RasterizerScanLine, Z.Agg.RasterizerScanlineClip, Z.Agg.VertexSource, Z.Agg.Scanline
- types: TAggLayerOrder, TAggStyleInfo, TAggCellInfo, TAggRasterizerCompoundAA, TAggRasterizerCompoundAAInteger, TAggRasterizerCompoundAADouble
- routines: AddStyle, AllocateMasterAlpha, GetMinX, GetMinY, GetMaxX, GetMaxY, GetFillingRule, SetFillingRule, Create, Destroy, Reset, ResetClipping, SetClipBox, LayerOrder, MasterAlpha, Styles, MoveTo, LineTo, MoveToDouble, LineToDouble, EdgeInteger, EdgeDouble, AddPath, MinStyle, MaxStyle, Sort, RewindScanLines, SweepStyles, ScanLineStart, ScanLineLength, Style, AllocateCoverBuffer, NavigateScanLine, HitTest, CalculateAlpha, SweepScanLine, AddVertex
### Z.Agg.RasterizerOutline.pas
- unit: Z.Agg.RasterizerOutline
- uses: Z.Agg.Basics, Z.Agg.RendererPrimitives, Z.Agg.VertexSource
- types: TAggRasterizerOutline
- routines: Create, MoveTo, LineTo, MoveToDouble, LineToDouble, Close, AddVertex, AddPath
### Z.Agg.RasterizerOutlineAA.pas
- unit: Z.Agg.RasterizerOutlineAA
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.LineAABasics, Z.Agg.VertexSource, Z.Agg.VertexSequence, Z.Agg.RendererOutlineAA, Z.Agg.Control
- types: TAggLineAAVertex, TAggDrawVars, TAggRasterizerOutlineAA
- routines: Initialize, GetAccurateJoin, GetRoundCap, SetAccurateJoin, SetRoundCap, Create, Destroy, Renderer, Draw, MoveTo, LineTo, MoveToDouble, LineToDouble, Render, AddVertex, AddPath, RenderAllPaths, RenderControl, CompareDistStart, CompareDistEnd, LineAAVertexFuncOperator
### Z.Agg.RasterizerScanLine.pas
- unit: Z.Agg.RasterizerScanLine
- uses: Z.Agg.Basics, Z.Agg.Scanline, Z.Agg.VertexSource
- types: TAggCustomRasterizerScanLine, TAggCustomBoundsRasterizerScanLine, IAggRasterizerScanline, TAggRasterizerScanLine
- routines: GetFillingRule, SetFillingRule, Reset, SetClipBox, AddPath, AddVertex, Sort, RewindScanLines, HitTest, GetMinX, GetMinY, GetMaxX, GetMaxY, Gamma, SweepScanLine, SweepScanLineEm
### Z.Agg.RasterizerScanLineAA.pas
- unit: Z.Agg.RasterizerScanLineAA
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.Scanline, Z.Agg.RasterizerScanLine, Z.Agg.VertexSource, Z.Agg.GammaFunctions, Z.Agg.ClipLiangBarsky
- types: TAggCellAA, TAggSortedY, TAggOutlineAA, TAggScanLineHitTest, TInitialStatus, TAggRasterizerScanLineAA
- routines: Create, Destroy, MoveTo, LineTo, Reset, AddCurrentCell, SetCurrentCell, SortCells, ScanLineNumCells, ScanLineCells, RenderLine, RenderHorizontalLine, AllocateBlock, GetNumSpans, ResetSpans, Finalize, AddCell, AddSpan, ClosePolygon, ClosePolygonNoClip, GetMinX, GetMinY, GetMaxX, GetMaxY, GetFillingRule, SetFillingRule, AutoClose, SetClipBox, Gamma, ApplyGamma, MoveToNoClip, LineToNoClip, ClipSegment, MoveToDouble, LineToDouble, Sort, RewindScanLines, SweepScanLine, NavigateScanLine, HitTest, CalculateAlpha, AddPath, AddVertex, PolyCoord
### Z.Agg.RasterizerScanlineClip.pas
- unit: Z.Agg.RasterizerScanlineClip
- uses: Z.Agg.Basics, Z.Agg.ClipLiangBarsky, Z.Agg.RasterizerCellsAA
- types: TAggRasterizerConv, TAggRasConvInt, TAggRasConvIntSat, TAggRasConvInt3x, TRasConvDouble, TRasConvDouble3x, TAggRasterizerScanLineClip, TAggRasterizerScanLineClipInteger, TAggRasterizerScanLineClipDouble, TAggRasterizerScanLineNoClip, TAggRasterizerScanLineClipInt, TAggRasterizerScanLineClipIntegerSat, TAggRasterizerScanLineClipInteger3x, TAggRasterizerScanLineDoubleClip, TAggRasterizerScanLineClipDouble3x
- routines: MulDiv, XI, Yi, Upscale, Downscale, Create, GetConverterType, ResetClipping, SetClipBox, MoveTo, LineTo, LineClipY, Destroy
### Z.Agg.RendererBase.pas
- unit: Z.Agg.RendererBase
- uses: Z.Agg.Basics, Z.Agg.RenderingBuffer, Z.Agg.PixelFormat, Z.Agg.Color32
- types: TAggRendererBase
- routines: InitializePixelFormatProcessor, GetWidth, GetHeight, GetXMin, GetYMin, GetXMax, GetYMax, GetBoundingXMin, GetBoundingYMin, GetBoundingXMax, GetBoundingYMax, Create, Destroy, SetClipBox, ResetClipping, ClipBoxNaked, InBox, FirstClipBox, NextClipBox, GetClipBox, BoundingClipBox, Clear, CopyPixel, BlendPixel, Pixel, CopyHorizontalLine, CopyVerticalLine, BlendHorizontalLine, BlendVerticalLine, CopyBar, BlendBar, BlendSolidHSpan, BlendSolidVSpan, CopyColorHSpan, BlendColorHSpan, BlendColorVSpan, CopyColorHSpanNoClip, BlendColorHSpanNoClip, BlendColorVSpanNoClip, ClipRectArea, CopyFrom, BlendFrom, BlendFromColor, BlendFromLUT
### Z.Agg.RendererMarkers.pas
- unit: Z.Agg.RendererMarkers
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.RendererBase, Z.Agg.RendererPrimitives, Z.Agg.EllipseBresenham
- types: TAggMarker, TAggRendererMarkers
- routines: Create, Visible, Square, Diamond, Circle, CrossedCircle, SemiEllipseLeft, SemiEllipseRight, SemiEllipseUp, SemiEllipseDown, TriangleLeft, TriangleRight, TriangleUp, TriangleDown, FourRays, Cross, Xing, Dash, dot, Pixel, Marker, Markers
### Z.Agg.RendererMultiClip.pas
- unit: Z.Agg.RendererMultiClip
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.Color32, Z.Agg.RenderingBuffer, Z.Agg.RendererBase, Z.Agg.PixelFormat
- types: TAggRendererMultiClip
- routines: GetBoundingXMin, GetBoundingYMin, GetBoundingXMax, GetBoundingYMax, Create, Destroy, GetBoundingClipBox, FirstClipBox, NextClipBox, ResetClipping, AddClipBox, CopyPixel, BlendPixel, Pixel, CopyHorizontalLine, CopyVerticalLine, BlendHorizontalLine, BlendVerticalLine, CopyBar, BlendBar, BlendSolidHSpan, BlendSolidVSpan, CopyColorHSpan, BlendColorHSpan, BlendColorVSpan, CopyFrom
### Z.Agg.RendererOutlineAA.pas
- unit: Z.Agg.RendererOutlineAA
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.Math, Z.Agg.LineAABasics, Z.Agg.DdaLine, Z.Agg.EllipseBresenham, Z.Agg.RendererBase, Z.Agg.GammaFunctions, Z.Agg.VertexSource
- types: TAggCustomDistanceInterpolator, TAggCustomDistance0Interpolator, TAggDistanceInterpolator0, TAggDistanceInterpolator1, TAggCustomDistance2Interpolator, TAggDistanceInterpolator2, TAggDistanceInterpolator3, TAggCustomLineInterpolator, TAggRendererOutlineAA, TAggCustomLineInterpolatorAA, TAggLineInterpolatorAA0, TAggLineInterpolatorAA1, TAggLineInterpolatorAA2, TAggLineInterpolatorAA3, TAggLineProfileAA, TCompareFunction, TAggRendererOutline
- routines: IncX, DecX, IncY, DecY, SetIncX, SetDecX, SetIncY, SetDecY, GetDeltaX, GetDeltaY, GetDistance, Create, GetDeltaXStart, GetDeltaYStart, GetDeltaXEnd, GetDeltaYEnd, GetDistanceStart, GetDistanceEnd, GetWidth, GetCount, StepHorizontal, StepVertical, GetVertical, StepHorizontalBase, StepVerticalBase, Destroy, SetMinWidth, SetSmootherWidth, SetGamma, SetWidth, GetValue, Profile, GetAccurateJoinOnly, GetSubpixelWidth, SetColor, Semidot, Line0, Line1, Line2, Line3, SetProfile, GetColor, Cover, BlendSolidHSpan, BlendSolidVSpan, SemidotHorizontalLine
### Z.Agg.RendererOutlineImage.pas
- unit: Z.Agg.RendererOutlineImage
- uses: Math, Z.Agg.Basics, Z.Agg.Color32, Z.Agg.LineAABasics, Z.Agg.DdaLine, Z.Agg.RenderingBuffer, Z.Agg.RendererBase, Z.Agg.RendererOutlineAA, Z.Agg.PatternFiltersRgba
- types: TAggPixelSource, TAggLineImageScale, TAggLineImagePattern, TAggLineImagePatternPow2, TAggDistanceInterpolator4, TAggRendererOutlineImage, TAggLineInterpolatorImage
- routines: GetWidth, GetHeight, GetWidthDouble, GetHeightDouble, Pixel, Create, SetFilter, Destroy, Build, GetDeltaX, GetDeltaXEnd, GetDeltaXStart, GetDeltaY, GetDeltaYEnd, GetDeltaYStart, GetDistance, GetDistanceStart, GetDistPict, GetDistanceEnd, IncX, DecX, IncY, DecY, SetIncX, SetDecX, SetIncY, SetDecY, GetPatternEnd, GetVertical, StepHorizontal, StepVertical, SetScaleX, GetScaleX, SetStartX, GetStartX, SetPattern, GetPatternWidth, GetAccurateJoinOnly, GetSubpixelWidth, BlendColorHSpan, BlendColorVSpan, Semidot, Line0, Line1, Line2, Line3
### Z.Agg.RendererPrimitives.pas
- unit: Z.Agg.RendererPrimitives
- uses: Z.Agg.Basics, Z.Agg.RendererBase, Z.Agg.Color32, Z.Agg.DdaLine, Z.Agg.EllipseBresenham
- types: TAggRendererPrimitives
- routines: SetFillColor, SetLineColor, Create, Coord, Rectangle, SolidRectangle, OutlinedRectangle, Ellipse, SolidEllipse, OutlinedEllipse, Line, MoveTo, LineTo
### Z.Agg.RendererScanLine.pas
- unit: Z.Agg.RendererScanLine
- uses: Z.Agg.Basics, Z.Agg.RendererBase, Z.Agg.Color32, Z.Agg.Scanline, Z.Agg.ScanlinePacked, Z.Agg.ScanlineBin, Z.Agg.SpanGenerator, Z.Agg.SpanAllocator, Z.Agg.RasterizerScanLine, Z.Agg.RasterizerCompoundAA
- types: TAggCustomRendererScanLine, TAggRendererScanLineAA, TAggCustomRendererScanLineSolid, TAggRendererScanLineAASolid, TAggRendererScanLineBinSolid, TAggCustomStyleHandler
- routines: Prepare, Render, Create, Attach, SetColor, IsSolid, GetColor, GenerateSpan, RenderScanLineAASolid, RenderScanLinesAASolid, RenderScanLinesCompound, RenderScanLinesCompoundLayered
### Z.Agg.RenderingBuffer.pas
- unit: Z.Agg.RenderingBuffer
- uses: Z.Agg.Basics
- types: TAggRowDataType, TAggSpanData, TAggRenderingBuffer
- routines: Initialize, GetPixelPointer, GetStrideAbs, Create, Destroy, Attach, RowXY, Row, NextRow, Rows, CopyFrom, Clear
### Z.Agg.RenderingBufferDynaRow.pas
- unit: Z.Agg.RenderingBufferDynaRow
- uses: Z.Agg.Basics, Z.Agg.RenderingBuffer
- types: TAggRenderingBufferDynaRow
- routines: Create, Destroy, Init, GetByteWidth, RowXY, Row
### Z.Agg.RenderScanlines.pas
- unit: Z.Agg.RenderScanlines
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.RasterizerScanLine, Z.Agg.Scanline, Z.Agg.RendererScanLine, Z.Agg.VertexSource
- routines: RenderScanLines, RenderAllPaths
### Z.Agg.RoundedRect.pas
- unit: Z.Agg.RoundedRect
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.Arc
- types: TAggRoundedRect
- routines: SetApproximationScale, GetApproximationScale, Create, Destroy, Rect, radius, NormalizeRadius, Rewind, Vertex
### Z.Agg.Scanline.pas
- unit: Z.Agg.Scanline
- uses: Z.Agg.Basics
- types: TAggSpanRecord, TAggCustomSpan, TAggCustomScanLine, TAggEmbeddedScanLine
- routines: GetX, GetLength, Covers, IncOperator, GetNumSpans, GetY, Reset, ResetSpans, Finalize, AddCell, AddCells, AddSpan, GetBegin, Init, Setup
### Z.Agg.ScanlineBin.pas
- unit: Z.Agg.ScanlineBin
- uses: Z.Agg.Basics, Z.Agg.Scanline
- types: TAggSpanBin, TAggScanLineBin, TConstIterator
- routines: GetX, GetLength, Create, IncOperator, GetY, GetNumSpans, Destroy, Reset, ResetSpans, Finalize, AddCell, AddSpan, GetBegin
### Z.Agg.ScanlineBooleanAlgebra.pas
- unit: Z.Agg.ScanlineBooleanAlgebra
- uses: Z.Agg.Basics, Z.Agg.RasterizerScanLine, Z.Agg.Scanline, Z.Agg.RendererScanLine
- types: TAggBoolScanLineOp, TAggBoolScanLineFunctor, TAggBoolScanLineFunctor1, TAggBoolScanLineFunctor2, TAggBoolScanLineFormula
- routines: Create1, Create2, BoolScanLineSubtractShapesAA, BoolScanLineXORShapesAbsDiffAA, BoolScanLineXORShapesSaddleAA, BoolScanLineXORShapesAA, BoolScanLineIntersectShapesAA, BoolScanLineUniteShapesAA, BoolScanLineCombineShapesAA, BoolScanLineSubtractShapesBin, BoolScanLineXORShapesBin, BoolScanLineIntersectShapesBin, BoolScanLineUniteShapesBin, BoolScanLineCombineShapesBin
### Z.Agg.ScanlinePacked.pas
- unit: Z.Agg.ScanlinePacked
- uses: Z.Agg.Basics, Z.Agg.Scanline
- types: TAggSpanPacked8, TAggScanLinePacked8, TConstIterator
- routines: GetX, GetLength, Create, Covers, IncOperator, GetY, GetNumSpans, Destroy, Reset, ResetSpans, Finalize, AddCell, AddCells, AddSpan, GetBegin
### Z.Agg.ScanlineStorageAA.pas
- unit: Z.Agg.ScanlineStorageAA
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.Scanline, Z.Agg.RendererScanLine, Z.Agg.RenderScanlines, Z.Agg.RasterizerScanLine
- types: TAggExtraSpan, TAggScanLineCellStorage, TAggSpanDataSS, TAggScanLineDataSS, TAggSpanSS, TAggCustomScanLineStorageAA, TAggEmbeddedScanLineSS, TConstIterator, TAggScanLineStorageAA8, TAggScanLineStorageAA16, TAggScanLineStorageAA32, TAggEmbeddedScanLineSA, TAggSerializedScanLinesAdaptorAA, TAggSerializedScanLinesAdaptorAA8, TAggSerializedScanLinesAdaptorAA16, TAggSerializedScanLinesAdaptorAA32
- routines: ArrayOperator, Create, Destroy, RemoveAll, AddCells, AssignOperator, CopyExtraStorage, Init, GetX, GetLength, Covers, IncOperator, Reset, GetY, GetNumSpans, GetBegin, Setup, Prepare, Render, GetMinX, GetMinY, GetMaxX, GetMaxY, RewindScanLines, SweepScanLine, ByteSize, WriteInt32, Serialize, ScanLineByIndex, SpanByIndex, CoversByIndex, GetSize, ReadInt32, ReadInt32u
### Z.Agg.ScanlineStorageBin.pas
- unit: Z.Agg.ScanlineStorageBin
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.Scanline, Z.Agg.RendererScanLine, Z.Agg.RenderScanlines, Z.Agg.RasterizerScanLine
- types: TAggSpanData, TAggScanLineData, TAggScanLineStorageBin, TAggEmbeddedScanLineBin, TConstIterator, TAggEmbeddedScanLineA, TAggSerializedScanLinesAdaptorBin
- routines: GetX, GetLength, Create, IncOperator, GetY, GetNumSpans, Destroy, Reset, GetBegin, Setup, GetMinX, GetMinY, GetMaxX, GetMaxY, Prepare, Render, RewindScanLines, SweepScanLine, ByteSize, WriteInt32, Serialize, ScanLineByIndex, SpanByIndex, ReadInt32, Init
### Z.Agg.ScanlineUnpacked.pas
- unit: Z.Agg.ScanlineUnpacked
- uses: Z.Agg.Basics, Z.Agg.Scanline, Z.Agg.AlphaMaskUnpacked8
- types: TAggSpanUnpacked8, TAggScanLineUnpacked8, TConstIterator, TAggScanLineUnpacked8AlphaMask
- routines: GetX, GetLength, Create, Covers, IncOperator, GetY, GetNumSpans, Destroy, Reset, ResetSpans, GetBegin, Finalize, AddCell, AddCells, AddSpan
### Z.Agg.ShortenPath.pas
- unit: Z.Agg.ShortenPath
- uses: Z.Agg.Basics, Z.Agg.VertexSequence
- routines: ShortenPath
### Z.Agg.SimulEq.pas
- unit: Z.Agg.SimulEq
- uses: Z.Agg.Basics
- routines: SwapArrays, MatrixPivot, SimulEqSolve
### Z.Agg.SpanAllocator.pas
- unit: Z.Agg.SpanAllocator
- uses: Z.Agg.Basics, Z.Agg.Color32
- types: TAggSpanAllocator
- routines: Create, Destroy, Allocate, Span
### Z.Agg.SpanConverter.pas
- unit: Z.Agg.SpanConverter
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanGenerator
- types: TAggSpanConvertor, TAggSpanConverter
- routines: Convert, Create, Prepare, Generate
### Z.Agg.SpanGenerator.pas
- unit: Z.Agg.SpanGenerator
- uses: Z.Agg.Basics, Z.Agg.SpanAllocator, Z.Agg.VertexSource, Z.Agg.Color32
- types: TAggSpanGenerator
- routines: SetAllocator, Create, Prepare, Generate
### Z.Agg.SpanGouraud.pas
- unit: Z.Agg.SpanGouraud
- uses: Z.Agg.Basics, Z.Agg.Math, Z.Agg.SpanAllocator, Z.Agg.SpanGenerator, Z.Agg.Color32, Z.Agg.VertexSource
- types: TAggCoordType, TAggSpanGouraud
- routines: ArrangeVertices, Create, SetColors, Triangle, Rewind, Vertex
### Z.Agg.SpanGouraudGray.pas
- unit: Z.Agg.SpanGouraudGray
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.DdaLine, Z.Agg.SpanGouraud, Z.Agg.SpanAllocator, Z.Agg.Math
- types: TAggGrayCalc, TAggSpanGouraudGray
- routines: Init, Calculate, Create, Prepare, Generate
### Z.Agg.SpanGouraudRgba.pas
- unit: Z.Agg.SpanGouraudRgba
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.DdaLine, Z.Agg.SpanGouraud, Z.Agg.SpanAllocator, Z.Agg.Math
- types: TAggRgbaCalc, TAggSpanGouraudRgba
- routines: Init, Calc, Create, Prepare, Generate
### Z.Agg.SpanGradient.pas
- unit: Z.Agg.SpanGradient
- uses: Math, Z.Agg.Basics, Z.Agg.SpanAllocator, Z.Agg.SpanGenerator, Z.Agg.Math, Z.Agg.Array_LIB, Z.Agg.SpanInterpolatorLinear, Z.Agg.Color32
- types: TAggCustomGradient, TAggSpanGradient, TAggGradientLinearColor, TAggCustomGradientClass, TAggGradientRadial, TAggGradientCircle, TAggGradientRadialDouble, TAggGradientRadialFocus, TAggGradientRadialFocusExtended, TAggGradientX, TAggGradientY, TAggGradientDiamond, TAggGradientXY, TAggGradientSqrtXY, TAggGradientConic, TAggGradientRepeatAdaptor, TAggGradientReflectAdaptor
- routines: GetD1, GetD2, SetD1, SetD2, Create, Generate, GetSize, ArrayOperator, SetColors, Calculate, Init, radius, GetFocusX, GetFocusY, UpdateValues
### Z.Agg.SpanGradientAlpha.pas
- unit: Z.Agg.SpanGradientAlpha
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.Array_LIB, Z.Agg.SpanGradient, Z.Agg.SpanInterpolatorLinear, Z.Agg.SpanConverter
- types: TAggGradientAlpha, TAggSpanGradientAlpha, TAggGradientAlphaX, TAggGradientAlphaXU8, TAggGradientAlphaOneMinusXU8
- routines: GetD1, GetD2, SetD1, SetD2, Create, Convert, ArrayOperator
### Z.Agg.SpanGradientContour.pas
- unit: Z.Agg.SpanGradientContour
- uses: Math, Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanGradient, Z.Agg.PathStorage, Z.Agg.BoundingRect, Z.Agg.ConvCurve, Z.Agg.ConvStroke, Z.Agg.ConvTransform, Z.Agg.TransAffine, Z.Agg.RenderingBuffer, Z.Agg.RendererBase, Z.Agg.RendererScanLine, Z.Agg.RendererPrimitives, Z.Agg.RenderScanlines, Z.Agg.RasterizerOutline, Z.Agg.RasterizerScanLineAA, Z.Agg.Scanline, Z.Agg.ScanlineUnpacked, Z.Agg.PixelFormat, Z.Agg.PixelFormatGray
- types: TAggIntArray, TAggSingleArray, TAggGradientContour
- routines: SetFrame, Calculate, SetD1, SetD2, Create, Destroy, ContourCreate
### Z.Agg.SpanGradientImage.pas
- unit: Z.Agg.SpanGradientImage
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.Array_LIB, Z.Agg.SpanGradient, Z.Agg.PixelFormat, Z.Agg.PixelFormatRgba, Z.Agg.RenderingBuffer
- types: TAggOneColorFunction, TAggGradientImage
- routines: Create, GetSize, GetEntry, ArrayOperator, GetImageStride, GetPixelFormat, Destroy, ImageCreate, GetImageBuffer, Calculate, GetColorFunction
### Z.Agg.SpanImageFilter.pas
- unit: Z.Agg.SpanImageFilter
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.ImageFilters, Z.Agg.RenderingBuffer, Z.Agg.SpanGenerator, Z.Agg.SpanAllocator, Z.Agg.SpanInterpolatorLinear
- types: TAggSpanImageFilter
- routines: SetInterpolator, SetFilter, SetSourceImage, Create, GetBackgroundColor, SetBackgroundColor, SetFilterOffset
### Z.Agg.SpanImageFilterGray.pas
- unit: Z.Agg.SpanImageFilterGray
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.ImageFilters, Z.Agg.SpanImageFilter, Z.Agg.SpanAllocator, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer
- types: TAggSpanImageFilterGrayNN, TAggSpanImageFilterGrayBilinear, TAggSpanImageFilterGray2x2, TAggSpanImageFilterGray
- routines: Create, Generate
### Z.Agg.SpanImageFilterRgb.pas
- unit: Z.Agg.SpanImageFilterRgb
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.ImageFilters, Z.Agg.SpanImageFilter, Z.Agg.SpanAllocator, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer
- types: TAggSpanImageFilterRgbNN, TAggSpanImageFilterRgbBilinear, TAggSpanImageFilterRgb2x2, TAggSpanImageFilterRgb
- routines: Create, Generate
### Z.Agg.SpanImageFilterRgba.pas
- unit: Z.Agg.SpanImageFilterRgba
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.ImageFilters, Z.Agg.SpanImageFilter, Z.Agg.SpanAllocator, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer
- types: TAggSpanImageFilterRgbaNN, TAggSpanImageFilterRgbaBilinear, TAggSpanImageFilterRgba2x2, TAggSpanImageFilterRgba
- routines: Create, Generate
### Z.Agg.SpanImageResample.pas
- unit: Z.Agg.SpanImageResample
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanImageFilter, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggCustomSpanImageResample, TAggSpanImageResample, TAggSpanImageResampleAffine
- routines: GetBlurX, GetBlurY, GetScaleLimit, SetBlurX, SetBlurY, SetScaleLimit, Create, SetBlur, SetScaleLimitDouble, Prepare
### Z.Agg.SpanImageResampleGray.pas
- unit: Z.Agg.SpanImageResampleGray
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanImageResample, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanImageResampleGrayAffine, TAggSpanImageResampleGray
- routines: Create, Generate
### Z.Agg.SpanImageResampleRgb.pas
- unit: Z.Agg.SpanImageResampleRgb
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanImageResample, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanImageResampleRgbAffine, TAggSpanImageResampleRgb
- routines: Create, Generate
### Z.Agg.SpanImageResampleRgba.pas
- unit: Z.Agg.SpanImageResampleRgba
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanImageResample, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanImageResampleRgba, TAggSpanImageResampleRgbaAffine
- routines: Create, Generate
### Z.Agg.SpanInterpolatorAdaptor.pas
- unit: Z.Agg.SpanInterpolatorAdaptor
- uses: Z.Agg.Basics, Z.Agg.SpanInterpolatorLinear, Z.Agg.TransAffine
- types: TAggDistortion, TAggSpanInterpolatorAdaptor
- routines: Calculate, SetDistortion, Create, Coordinates
### Z.Agg.SpanInterpolatorLinear.pas
- unit: Z.Agg.SpanInterpolatorLinear
- uses: Z.Agg.Basics, Z.Agg.DdaLine, Z.Agg.TransAffine
- types: TAggSpanInterpolator, TAggSpanInterpolatorLinear, TAggSpanInterpolatorLinearSubdiv
- routines: GetTransformer, SetTransformer, Create, SetBegin, Resynchronize, IncOperator, Coordinates, LocalScale, SetSubdivShift
### Z.Agg.SpanInterpolatorPerspective.pas
- unit: Z.Agg.SpanInterpolatorPerspective
- uses: Math, Z.Agg.Basics, Z.Agg.TransPerspective, Z.Agg.SpanInterpolatorLinear, Z.Agg.DdaLine
- types: TAggSpanInterpolatorPerspectiveExact, TAggSpanInterpolatorPerspectiveLerp
- routines: Create, Destroy, QuadToQuad, RectToQuad, QuadToRect, IsValid, SetBegin, Resynchronize, IncOperator, Coordinates, LocalScale, Transform, GetIsValid
### Z.Agg.SpanInterpolatorTrans.pas
- unit: Z.Agg.SpanInterpolatorTrans
- uses: Z.Agg.Basics, Z.Agg.TransAffine, Z.Agg.SpanInterpolatorLinear
- types: TAggSpanInterpolatorTrans
- routines: Create, GetTransformer, SetTransformer, SetBegin, IncOperator, Coordinates
### Z.Agg.SpanPattern.pas
- unit: Z.Agg.SpanPattern
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.RenderingBuffer, Z.Agg.SpanGenerator, Z.Agg.SpanAllocator
- types: TAggSpanPatternBase, TAggWrapMode, TAggWrapModeRepeat, TAggWrapModeRepeatPow2, TAggWrapModeRepeatAutoPow2, TAggWrapModeReflect, TAggWrapModeReflectPow2, TAggWrapModeReflectAutoPow2
- routines: GetAlpha, SetAlpha, SetOffsetX, SetOffsetY, GetSourceImage, SetSourceImage, Create, GetAlphaInt, Init, Reset, FuncOperator, IncOperator
### Z.Agg.SpanPatternFilterGray.pas
- unit: Z.Agg.SpanPatternFilterGray
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanPattern, Z.Agg.SpanImageFilter, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanPatternFilterGrayNN, TAggSpanPatternFilterGrayBilinear, TAggSpanPatternFilterGray2x2, TAggSpanPatternFilterGray
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternFilterRgb.pas
- unit: Z.Agg.SpanPatternFilterRgb
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanPattern, Z.Agg.SpanImageFilter, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanPatternFilterRgbNN, TAggSpanPatternFilterRgbBilinear, TAggSpanPatternFilterRgb2x2, TAggSpanPatternFilterRgb
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternFilterRgba.pas
- unit: Z.Agg.SpanPatternFilterRgba
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanPattern, Z.Agg.SpanImageFilter, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggCustomSpanPatternFilterRgba, TAggSpanPatternFilterRgbaNN, TAggSpanPatternFilterRgbaBilinear, TAggSpanPatternFilterRgba2x2, TAggSpanPatternFilterRgba
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternResampleGray.pas
- unit: Z.Agg.SpanPatternResampleGray
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanPattern, Z.Agg.SpanImageResample, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanPatternResampleGrayAffine, TAggSpanPatternResampleGray
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternResampleRgb.pas
- unit: Z.Agg.SpanPatternResampleRgb
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanPattern, Z.Agg.SpanImageResample, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanPatternResampleRgbAffine, TAggSpanPatternResampleRgb
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternResampleRgba.pas
- unit: Z.Agg.SpanPatternResampleRgba
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.SpanPattern, Z.Agg.SpanImageResample, Z.Agg.SpanInterpolatorLinear, Z.Agg.RenderingBuffer, Z.Agg.SpanAllocator, Z.Agg.ImageFilters
- types: TAggSpanPatternResampleRgbaAffine, TAggSpanPatternResampleRgba
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternRgb.pas
- unit: Z.Agg.SpanPatternRgb
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.PixelFormat, Z.Agg.PixelFormatRgb, Z.Agg.SpanPattern, Z.Agg.SpanAllocator, Z.Agg.RenderingBuffer
- types: TAggSpanPatternRgb
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanPatternRgba.pas
- unit: Z.Agg.SpanPatternRgba
- uses: Z.Agg.Basics, Z.Agg.Color32, Z.Agg.PixelFormat, Z.Agg.PixelFormatRgba, Z.Agg.SpanPattern, Z.Agg.SpanAllocator, Z.Agg.RenderingBuffer
- types: TAggSpanPatternRgba
- routines: SetSourceImage, Create, Generate
### Z.Agg.SpanSolid.pas
- unit: Z.Agg.SpanSolid
- uses: Z.Agg.Basics, Z.Agg.SpanAllocator, Z.Agg.SpanGenerator, Z.Agg.Color32
- types: TAggSpanSolid
- routines: SetColor, GetColor, Create, Generate
### Z.Agg.SpanSubdivAdaptor.pas
- unit: Z.Agg.SpanSubdivAdaptor
- uses: Z.Agg.Basics, Z.Agg.SpanInterpolatorLinear, Z.Agg.TransAffine
- types: TAggSpanSubdivAdaptor
- routines: SetSubdivShift, SetInterpolator, GetTransformer, SetTransformer, Create, SetBegin, IncOperator, Coordinates, LocalScale
### Z.Agg.Spiral.pas
- unit: Z.Agg.Spiral
- uses: SysUtils, Z.Agg.Math, Z.Agg.Basics, Z.Agg.VertexSource
- types: TSpiral
- routines: Create, Rewind, Vertex
### Z.Agg.TransAffine.pas
- unit: Z.Agg.TransAffine
- uses: Math, Z.Agg.Math, Z.Agg.Basics
- types: TAggTransAffine, TAggProcTransform, TAggParallelogram, TAggTransAffineRotation, TAggTransAffineScaling, TAggTransAffineTranslation, TAggTransAffineSkewing, TAggTransAffineLineSegment, TAggTransAffineReflectionUnit, TAggTransAffineReflection
- routines: Create, ParlToParl, RectToParl, ParlToRect, Reset, InitializeTransforms, Multiply, PreMultiply, MultiplyInv, PreMultiplyInv, Invert, FlipX, FlipY, StoreTo, LoadFrom, Determinant, GetScale, IsIdentity, IsEqual, GetRotation, GetTranslation, GetScaling, GetScalingAbs, Assign, AssignAll, Translate, Rotate, Scale, Skew, IsEqualEpsilon, TransAffineRotation, TransAffineScaling, TransAffineSkewing, TransAffineTranslation
### Z.Agg.TransBilinear.pas
- unit: Z.Agg.TransBilinear
- uses: Z.Agg.Basics, Z.Agg.TransAffine, Z.Agg.SimulEq
- types: TAggIteratorX, TAggTransBilinear
- routines: Initialize, IncOperator, Create, QuadToQuad, RectToQuad, QuadToRect, GetBegin
### Z.Agg.TransDoublePath.pas
- unit: Z.Agg.TransDoublePath
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VertexSequence, Z.Agg.TransAffine
- types: TAggInternalStatus, TAggTransDoublePath
- routines: SetBaseLength, GetBaseLength, SetBaseHeight, GetBaseHeight, SetPreserveXScale, GetPreserveXScale, Create, Destroy, Reset, MoveTo1, LineTo1, MoveTo2, LineTo2, FinalizePaths, AddPaths, TotalLength1, TotalLength2, FinalizePath, Transform1
### Z.Agg.TransPerspective.pas
- unit: Z.Agg.TransPerspective
- uses: Math, Z.Agg.Basics, Z.Agg.Math, Z.Agg.SimulEq, Z.Agg.TransAffine
- types: TAggIteratorX23, TAggTransPerspective23, TAggQuadrilateral, TAggTransPerspective, TAggIteratorXRecord
- routines: Initialize, IncOperator, Create, QuadToQuad, RectToQuad, QuadToRect, GetBegin, OperatorInc, InitializeTransforms, CreateAffine, SquareToQuad, QuadToSquare, Reset, Invert, Translate, Rotate, Scale, Multiply, PreMultiply, MultiplyInv, PreMultiplyInv, MultiplyAffine, PreMultiplyAffine, MultiplyInvAffine, PreMultiplyInvAffine, StoreTo, LoadFrom, FromAffine, Determinant, DeterminantReciprocal, IsValid, IsIdentity, IsEqual, Rotation, Translation, Scaling, ScalingAbs
### Z.Agg.TransSinglePath.pas
- unit: Z.Agg.TransSinglePath
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VertexSequence, Z.Agg.TransAffine
- types: TAggInternalStatus, TAggTransSinglePath
- routines: SetBaseLength, SetPreserveXScale, GetTotalLength, Create, Destroy, Reset, MoveTo, LineTo, FinalizePath, AddPath
### Z.Agg.TransViewport.pas
- unit: Z.Agg.TransViewport
- uses: Z.Agg.Basics, Z.Agg.TransAffine
- types: TAggAspectRatio, TAggTransViewport
- routines: GetDeviceDeltaX, GetDeviceDeltaY, GetScale, GetByteSize, Create, PreserveAspectRatio, DeviceViewport, DeviceViewportNoUpdate, WorldViewport, WorldViewportNoUpdate, WorldViewportActual, InverseTransformScaleOnly, ToAffine, ToAffineScaleOnly, Update
### Z.Agg.TransWarpMagnifier.pas
- unit: Z.Agg.TransWarpMagnifier
- uses: Z.Agg.Basics, Z.Agg.TransAffine
- types: TAggTransWarpMagnifier
- routines: SetMagnification, SetRadius, Create, SetCenter
### Z.Agg.VcgenBSpline.pas
- unit: Z.Agg.VcgenBSpline
- uses: Z.Agg.Basics, Z.Agg.BSpline, Z.Agg.Array_LIB, Z.Agg.VertexSource
- types: TAggInternalStatus, TAggVcgenBSpline
- routines: SetInterpolationStep, Create, Destroy, RemoveAll, AddVertex, Rewind, Vertex
### Z.Agg.VcgenContour.pas
- unit: Z.Agg.VcgenContour
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.Math, Z.Agg.MathStroke, Z.Agg.VertexSource, Z.Agg.VertexSequence
- types: TAggInternalStatus, TAggVcgenContour
- routines: GetWidth, SetApproximationScale, SetAutoDetectOrientation, SetInnerJoin, SetInnerMiterLimit, SetLineJoin, SetMiterLimit, SetWidth, Create, Destroy, SetMiterLimitTheta, RemoveAll, AddVertex, Rewind, Vertex
### Z.Agg.VcgenDash.pas
- unit: Z.Agg.VcgenDash
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VertexSequence, Z.Agg.ShortenPath
- types: TAggInternalStatus, TAggVcgenDash
- routines: GetShorten, SetShorten, SetDashStart, CalculateDashStart, Create, Destroy, RemoveAllDashes, AddDash, RemoveAll, AddVertex, Rewind, Vertex
### Z.Agg.VcgenMarkersTerm.pas
- unit: Z.Agg.VcgenMarkersTerm
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.VertexSource, Z.Agg.VertexSequence
- types: TAggVcgenMarkersTerm
- routines: Create, Destroy, RemoveAll, AddVertex, Rewind, Vertex
### Z.Agg.VcgenSmoothPoly1.pas
- unit: Z.Agg.VcgenSmoothPoly1
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VertexSequence
- types: TAggStatusEnum, TAggVcgenSmoothPoly1
- routines: SetSmoothValue, GetSmoothValue, Calculate, Create, Destroy, RemoveAll, AddVertex, Rewind, Vertex
### Z.Agg.VcgenStroke.pas
- unit: Z.Agg.VcgenStroke
- uses: Z.Agg.Basics, Z.Agg.Array_LIB, Z.Agg.VertexSource, Z.Agg.VertexSequence, Z.Agg.MathStroke, Z.Agg.ShortenPath
- types: TAggStatusEnum, TAggVcgenStroke, TAggVcgenStrokeMath
- routines: GetWidth, SetApproximationScale, SetInnerJoin, SetInnerMiterLimit, SetLineCap, SetLineJoin, SetMiterLimit, SetShorten, SetWidth, Create, Destroy, SetMiterLimitTheta, RemoveAll, AddVertex, Rewind, Vertex, GetApproximationScale, GetInnerJoin, GetInnerMiterLimit, GetLineCap, GetLineJoin, GetMiterLimit
### Z.Agg.VcgenVertexSequence.pas
- unit: Z.Agg.VcgenVertexSequence
- uses: Z.Agg.Basics, Z.Agg.VertexSequence, Z.Agg.ShortenPath, Z.Agg.VertexSource
- types: TAggVcgenVertexSequence
- routines: SetShorten, GetShorten, Create, Destroy, RemoveAll, AddVertex, Rewind, Vertex
### Z.Agg.VertexSequence.pas
- unit: Z.Agg.VertexSequence
- uses: Z.Agg.Basics, Z.Agg.Array_LIB
- types: TAggFuncVertexSequence, TAggVertexSequence, TAggVertexDistance, TAggVertexDistCmd
- routines: Create, Add, ModifyLast, Close, VertexDisTAggFuncOperator
### Z.Agg.VertexSource.pas
- unit: Z.Agg.VertexSource
- uses: Z.Agg.Basics
- types: TAggCustomVertexSource, TAggVertexSource
- routines: GetPathCount, Rewind, Vertex, FuncOperatorGamma, GetPathID, RemoveAll, AddVertex
### Z.Agg.VpGen.pas
- unit: Z.Agg.VpGen
- uses: Z.Agg.VertexSource
- types: IAggVpgenInterface, TAggCustomVpgen
- routines: Reset, MoveTo, LineTo, Create
### Z.Agg.VpGenClipPolygon.pas
- unit: Z.Agg.VpGenClipPolygon
- uses: Z.Agg.Basics, Z.Agg.VertexSource, Z.Agg.VpGen, Z.Agg.ClipLiangBarsky
- types: TAggVpgenClipPolygon
- routines: GetX1, GetY1, GetX2, GetY2, GetAutoClose, GetAutoUnclose, ClippingFlags, Create, Vertex, SetClipBox, Reset, MoveTo, LineTo
### Z.Agg.VpGenClipPolyline.pas
- unit: Z.Agg.VpGenClipPolyline
- uses: Z.Agg.Basics, Z.Agg.VpGen, Z.Agg.VertexSource
- types: TAggClippingFlag, TAggClippingFlags, TAggVpgenClipPolyline
- routines: MovePoint, ClippingFlagsX, ClippingFlagsY, ClippingFlags, ClipLineSegment, GetX1, GetY1, GetX2, GetY2, GetAutoClose, GetAutoUnclose, Create, Reset, MoveTo, LineTo, Vertex, SetClipBox
### Z.Agg.VpGenSegmentator.pas
- unit: Z.Agg.VpGenSegmentator
- uses: Z.Agg.Basics, Z.Agg.VpGen, Z.Agg.VertexSource
- types: TAggVpgenSegmentator
- routines: SetApproximationScale, GetAutoClose, GetAutoUnclose, Create, Reset, MoveTo, LineTo, Vertex
### Z.DrawEngine.BoxListTool.pas
- unit: Z.DrawEngine.BoxListTool
- types: TBox_Data, TBox_Data_List__
- routines: DoAdd__, DoFree__, Pick_Box_, Create, Destroy, Down, Move, Up, ScaleFromWheelDelta, ScrollFromWheelDelta, Get_Scroll, ScrollTo, Pick, Compute_Screen_Box_Size, Draw_Screen, DoAdd, DoFree, DoDraw, DoDown, DoMove, DoUp, DoClick, Add
### Z.DrawEngine.Chart.All.pas
- unit: Z.DrawEngine.Chart.All
- uses: Z.DrawEngine.Chart.Reference, Z.DrawEngine.Chart.Line, Z.DrawEngine.Chart.Area, Z.DrawEngine.Chart.Bar, Z.DrawEngine.Chart.Scatter, Z.DrawEngine.Chart.Pie, Z.DrawEngine.Chart.Histogram, Z.DrawEngine.Chart.Candle, Z.DrawEngine.Chart.ErrorBar, Z.DrawEngine.Chart.Roc, Z.DrawEngine.Chart.Box, Z.DrawEngine.Chart.Heatmap
### Z.DrawEngine.Chart.Area.pas
- unit: Z.DrawEngine.Chart.Area
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series, Z.DrawEngine.Chart.Line
- types: TChartAreaSeries
- routines: Create, SeriesTypeName, RequiresZeroBase, SetParam, GetParam, Draw
### Z.DrawEngine.Chart.Axis.pas
- unit: Z.DrawEngine.Chart.Axis
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas
- types: TChartAxisScale, TChartAxisDirection, TChartTick, TChartTicks, TChartAxis
- routines: GetTickCountActual, GetTick, CategoryLabel, SetCategories, BuildLinearTicks, BuildLogTicks, BuildCategoryTicks, BuildTimeTicks, Create, SetRange, ResetRange, Prepare, ValueToPixel, PixelToValue, BuildTicks, MeasureLabels, MeasureFull, DrawGrid, DrawAxis, FormatValue, AddCategory, ClearCategories, ChartNiceNumber
### Z.DrawEngine.Chart.Bar.pas
- unit: Z.DrawEngine.Chart.Bar
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartBarSeries
- routines: BandHalfWidth, Create, SeriesTypeName, RequiresZeroBase, IsBarLike, SetParam, GetParam, Draw
### Z.DrawEngine.Chart.Base.pas
- unit: Z.DrawEngine.Chart.Base
- uses: SysUtils, Classes, Math, Types, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine
- types: TChartCoordMode, TChartTextAlign, TChartTextBaseline, TChartMarkerStyle, TChartLegendPosition, TArrayTDEColor, TChartStringArray, TChartRange, TChartTheme, TChartStackBucket, TChartStackAccumulator, TChartLayoutInfo
- routines: Reset, Include, IncludeRange, Expand, Normalize, Span, IsEmpty, Clamp, GetPalette, GetPaletteCount, Create, Assign, IndexOfGroup, EnsureBucket, EnsureRows, BaseOf, Add, ChartColor, ChartColorAlpha, ChartContrastColor, ChartColorHex, ChartColorToHex, ChartColorMix, ChartColorLighten, ChartColorDarken, ChartTryStrToFloat, ChartStrToFloatDef, ChartStrToIntDef, ChartStrToBoolDef, ChartStrToColorDef, ChartStrToMarkerDef, ChartSplitParams, ChartBoolText, ChartFormatSettings, ChartFormatNumber, ChartFormatTick, ChartTrimFloatText, ChartRect, ChartRectWidth, ChartRectHeight, ChartRectIsEmpty, ChartRectCentrePoint, ChartRectDeflate, ChartRectInflate, ChartRectIntersect, ChartRectContains, ChartRectContainsRect, ChartVec, ChartPointInRect, ChartDecodeTextBytes, ChartLoadTextFile
### Z.DrawEngine.Chart.Box.pas
- unit: Z.DrawEngine.Chart.Box
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartBoxGroup, TChartBoxGroups, TChartBoxSeries
- routines: FindGroup, GetGroupCount, SortValues, ComputeStats, GroupColor, BoxRectPixels, Create, SeriesTypeName, Prepare, PrepareTheme, UsesCategoryAxis, ProvidesCategories, ProvidedCategoryCount, ProvidedCategoryText, SetParam, GetParam, UpdateRange, Draw, LegendItemCount, LegendText, LegendColor
### Z.DrawEngine.Chart.Candle.pas
- unit: Z.DrawEngine.Chart.Candle
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartCandleSeries
- routines: BandHalfWidth, Create, SeriesTypeName, Prepare, UpdateRange, LegendColor, SetParam, GetParam, Draw
### Z.DrawEngine.Chart.Canvas.pas
- unit: Z.DrawEngine.Chart.Canvas
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base
- types: TChartPolylineRuns, TChartCanvas
- routines: GetClipRect, GetClipCount, AppendPoint, FlushRun, Create, SetClip, ResetClip, PushClip, PopClip, ClipLine, ClipPolygon, ClipPolyline, IsVisiblePoint, IsVisibleRect, Line, DashedLine, Polyline, SmoothPolyline, FillPolygon, Rectangle, FillRectangle, Circle, Marker, TextSize, TextRect, Text, TextRotated, PointOffset
### Z.DrawEngine.Chart.Data.pas
- unit: Z.DrawEngine.Chart.Data
- uses: SysUtils, Classes, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine.Chart.Base
- types: TChartColumnKind, TChartColumn, TChartDataTable
- routines: GetNumber, GetText, Create, Clear, SetRowCount, SetNumber, SetText, HasValue, GetColumnCount, GetColumnByIndex, GetColumnByName, Destroy, AddColumn, FindColumn, IndexOfColumn, EnsureColumn, AddRow, LoadCSVFile, LoadCSVText, ToText, ChartParseCSVLine, ChartGuessDelimiter
### Z.DrawEngine.Chart.ErrorBar.pas
- unit: Z.DrawEngine.Chart.ErrorBar
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series, Z.DrawEngine.Chart.Line
- types: TChartErrorBarSeries
- routines: RowYError, RowXError, HasYError, HasXError, Create, SeriesTypeName, Prepare, SetParam, GetParam, UpdateRange, Draw
### Z.DrawEngine.Chart.Heatmap.pas
- unit: Z.DrawEngine.Chart.Heatmap
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartHeatmapSeries
- routines: FindOrAddKey, RowKey, HeatColor, ValueText, GetColumnCount, GetRowCount, Create, SeriesTypeName, Prepare, UsesCategoryAxis, ProvidesCategories, ProvidedCategoryCount, ProvidedCategoryText, SetParam, GetParam, UpdateRange, Draw, LegendItemCount, LegendText, LegendColor
### Z.DrawEngine.Chart.Histogram.pas
- unit: Z.DrawEngine.Chart.Histogram
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartHistogramSeries
- routines: GetEdge, GetCountValue, ComputeBins, BinCountActual, Create, SeriesTypeName, UsesCategoryAxis, RequiresZeroBase, RequiresIntegerAxis, Prepare, UpdateRange, SetParam, GetParam, Draw
### Z.DrawEngine.Chart.Legend.pas
- unit: Z.DrawEngine.Chart.Legend
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartLegendItem, TChartLegendItems, TChartLegend
- routines: Create, BuildItems, ItemCount, Item, MeasureVertical, MeasureHorizontal, DrawVertical, DrawHorizontal
### Z.DrawEngine.Chart.Line.pas
- unit: Z.DrawEngine.Chart.Line
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartLineSeries
- routines: GetSmooth, SetSmooth, SamplePoint, Create, SeriesTypeName, SetParam, GetParam, Draw
### Z.DrawEngine.Chart.pas
- unit: Z.DrawEngine.Chart
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series, Z.DrawEngine.Chart.Legend, Z.DrawEngine.Chart.Reference
- types: TChart
- routines: GetSeries, GetSeriesCount, GetSeriesByName, GetReference, GetReferenceCount, GetAnnotation, GetAnnotationCount, ClearSeries, BuildCategories, ArrangeBars, ComputeRanges, ApplyRanges, ComputePlotRect, DrawTitles, DrawFooter, BuildDiagnostics, Create, Destroy, AddSeries, AddSeriesAuto, AddSeriesObject, RemoveSeries, Clear, AddReferenceLine, RemoveReferenceLine, ClearReferences, AddAnnotation, RemoveAnnotation, ClearAnnotations, ApplyTheme, ApplyThemeObject, Render
### Z.DrawEngine.Chart.Pie.pas
- unit: Z.DrawEngine.Chart.Pie
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartPieSlice, TChartPieSeries
- routines: BuildSlices, Create, SeriesTypeName, UsesAxes, PrepareTheme, SetParam, GetParam, LegendItemCount, LegendText, LegendColor, Draw
### Z.DrawEngine.Chart.Reference.pas
- unit: Z.DrawEngine.Chart.Reference
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Axis
- types: TChartStrokeStyle, TChartReferenceLine, TChartAnnotation
- routines: SetColor, Create, ResolvedLabel, Draw, ChartStrokeLengths
### Z.DrawEngine.Chart.Roc.pas
- unit: Z.DrawEngine.Chart.Roc
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartRocPoint, TChartRocPoints, TChartRocSeries
- routines: SortPoints, BuildCurve, Create, SeriesTypeName, Prepare, SetParam, GetParam, UpdateRange, Draw, LegendText
### Z.DrawEngine.Chart.Scatter.pas
- unit: Z.DrawEngine.Chart.Scatter
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series
- types: TChartScatterSeries
- routines: Create, SeriesTypeName, SetParam, GetParam, Draw
### Z.DrawEngine.Chart.Series.pas
- unit: Z.DrawEngine.Chart.Series
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Data
- types: TChartSeries, TChartSeriesClass, TChartSeriesArray, TChartDrawContext
- routines: GetCategoryX, SetXColumn, SetYColumn, SetColor, ClearResolution, MarkInvalid, Create, SeriesTypeName, Prepare, PrepareTheme, UpdateRange, Draw, SetParam, GetParam, UsesAxes, UsesCategoryAxis, ProvidesCategories, ProvidedCategoryCount, ProvidedCategoryText, RequiresIntegerAxis, RequiresZeroBase, IsBarLike, SetBarLayout, LegendItemCount, LegendText, LegendColor, SetDefaultColor, XValue, YValue, HasSample, RowCountOf, EffectiveStackGroup, SampleXRange, RegisterChartSeries, FindChartSeriesClass, CreateChartSeries, ChartSeriesTypeNames, IsChartSeriesRegistered, SuggestChartSeriesType
### Z.DrawEngine.H264.pas
- unit: Z.DrawEngine.H264
- types: TDrawEngine_H264
- routines: Create, Destroy, Progress, Flush, FrameCount, H264Size, PerSecondFrame
### Z.DrawEngine.pas
- unit: Z.DrawEngine
- types: TDrawEngine, TDrawEngine_Raster, TEffect, TDEColor, TDEVec, TDERect, TDEFloat, TPolyDrawOption, TDSegmentionText, TDSegmentionLine, TDArraySegmentionText, TDSegmentionText_Draw_, TDSegmentionText_Draw_Info, TDViewerOption, TDViewerOptions, TScroll_Text_Direction, TSequenceAnimationBase, TParticles, TDE4V, TDETexture, TDETexture_Pool_Decl, TDETexture_Pool, TDETextureClass, TGetTexture, TDrawEngineInterface, TDrawCommandParam_1Float, TDrawCommandParam_1Rect, TDrawCommandParam_PT_Color, TDrawCommandParam_Rect_Color, TDrawCommandParam_Polygon, TDrawCommandParam_DrawText, TDrawCommandParam_Picture, TCustomDraw_Method, TDrawCommandParam_Custom, TDrawCommandType, TDrawExecute, TDrawCommand, TTextureOutputState, TTextureOutputStateBuffer, TDrawQueue, TDrawEngine_UIBase, TDrawEngine_UI_Pool_Decl, TDrawEngine_UIClick, TDrawEngine_UI_Pool, TDrawEngine_UIClass, TDrawEngine_RectButton, TBullet_AngleTransform, TBullet_Base, TOnBulletRender, TBullet_Text, TBullet_Text_OverlapShadow, TBullet_Picture, TBullet_Picture_OverlapShadow, TBullet_SequenceAnimation, TBullet_Pool_Decl, TBullet_Pool, TBulletPool, TSequence_Animation_Base_Pool_Decl, TSequence_Animation_Play_Mode, TSequence_Animation_Base_Pool, TParticles_Pool_Decl, TParticle_Data, TParticle_Data_Pool, TTParticleClass, TParticles_Pool, TEffect_Mode, TDrawEngine_Pool_Data, TDrawEngine_Pool_Data_List_Decl, TDrawEngine_Pool_Data_List, TDrawEngineClass, TDrawEnginePool, TDrawTextExpressionRunTime, TDrawTextExpressionRunTimeClass, TSoftRaster_TextCoordinate, TSoftRaster_TextCoordinate_List, TDeflectionPolygonListRenderer, TScroll_Text_Data_Source, TScroll_Text_Data_Source_Pool_Decl, TScroll_Text_Data_Source_Pool, TText_Size_Cache_Pool, TDArraySegmentionText_Cache_Pool_Decl, TDArraySegmentionText_Cache_Pool, TRasterHelper_, TBox_Instance, TBox_Instance_Array, TBox_Instance_Matrix
- routines: IsEqual, IsZero, Width, Height, MakeRectV2, MakeRectf, BoundRect, Centroid, Add, Scale, GetDistance, GetAngleDistance, MovementToLerp, MovementToDistance, MovementToDistanceCompleteTime, Fit, Create, Destroy, DrawUsage, ReleaseGPUMemory, NoUsage, Sync_Memory_To_GPU, StaticShadow, ReleaseNoUsageTextureMemory, SetSize, SetLineWidth, DrawDotLine, DrawLine, DrawRect, FillRect, DrawEllipse, FillEllipse, FillPolygon, DrawText, DrawPicture, Flush, ResetState, BeginDraw, EndDraw, CurrentScreenSize, GetTextSize, ReadyOK, IsNormal, DoFreeData, Execute, CopyTo, Assign, Clear, DrawUserCustom, BeginCaptureShadow, EndCaptureShadow, BuildTextureOutputState, PickQueue, TapDown, TapMove, TapUp, DoClick, DoDraw, DoFree, Prepare, Progress, Render, GetFinalAngle, Angle, GetBulletPosition, SetBulletPosition, GetBulletRollAngle, SetBulletRollAngle, StartBulletMovement, DoneBulletMovement, StartBulletRoll, DoneBulletRoll, StopBullet, PauseBullet, ResumeBullet, BulletStep, BulletProgress, DebugRender, RenderBoxIsOverlap, SequenceAnimationPlaying, GetOverAnimationSmoothAlpha, IsOver, SequenceIndex, SequenceFrameRect, LoadFromStream, SaveToStream, MakeParticle, VisibledParticle, FinishAndDelayFree, Reset, Draw, DrawInScene, CadencerProgress, ClearActivtedTimeOut, GetEng, EngNum, cc, oprt_size, oprt_id, oprt_line, oprt_box_rgba, oprt_rgba, oprt_bgra, oprt_red, oprt_green, oprt_blue, oprt_alpha, oprt_r, oprt_g, oprt_b, oprt_a, oprt_BK_rgba, oprt_BK_bgra, oprt_BK_red, oprt_BK_green, oprt_BK_blue, oprt_BK_alpha, oprt_BK_r, oprt_BK_g, oprt_BK_b, oprt_BK_a, CustomCreate, PrepareRegistation, DEColor2RasterColor, Engine, SetWorkMemory, RebuildConfigure, BuildRendererConfigure, SaveRendererConfigure, LoadRendererConfigure, SetDrawInterface, DoFlush, DoTapDown, DoTapMove, DoTapUp, GetUserVariants, GetUserObjects, GetUserAutoFreeObjects, SceneToScreen, ScreenToScene, GetCameraR, SetCameraR, GetCamera_Centre, SetCamera_Centre, GetCamera_LeftTop, SetCamera_LeftTop, GetCamera_RightBottom, SetCamera_RightBottom, ScaleCamera, ScaleCameraFromWheelDelta, ResetCamera, ScreenCentreToScene, ScreenRectToScene, ScreenRectV2, ScreenV2Rect4, SetSizeAndOffset, Screen_Size_Vec, SceneWidth, SceneHeight, Scene_Size_Vec, Compute_Screen_Box, Compute_Scale_Position_Box, SetDrawBounds, ClearTextCache, Compute_Text_Scale_Position_Box, GetTextSizeR, ComputeScaleTextSize, ClearScrollText, PostScrollText, GetLastPostScrollText, ClearUI, AllUINoVisibled, CaptureShadow, LastCaptureScreenShadowOffsetVec, LastCaptureScreenShadowAlpha, ScreenRectInScreen, SceneRectInScreen, DrawOutSideSmoothArrayLine, DrawOutSideSmoothArrayLineInScene, DrawInSideSmoothArrayLine, DrawInSideSmoothArrayLineInScene, DrawArrayLine, DrawArrayLineInScene, DrawOutSideSmoothPL, DrawOutSideSmoothPLInScene, DrawInSideSmoothPL, DrawInSideSmoothPLInScene, DrawPL, DrawPLInScene, DrawPolyInScene, DrawPolyExpandInScene, DrawTriangle, DrawTriangleInScene, DrawDotLineInScene, DrawLineInScene, DrawCorner, DrawCornerInScene, DrawDE4V, DrawDE4VInScene, DrawScreenPoint, DrawScreenPointInScene, DrawCross, DrawPoint, DrawPointInScene, DrawDotLinePoint, DrawDotLinePointInScene, DrawArrayVec2, DrawArrayVec2InScene, DrawBox, DrawBoxInScene, DrawLabelBox, DrawLabelBoxInScene, DrawDotLineBox, DrawDotLineBoxInScene, FillBox, FillBoxInScene, DrawEllipseInScene, FillEllipseInScene, FillPolygonInScene, DrawPolygon, DrawPolygonInScene, DrawPolygonDotLine, DrawPolygonDotLineInScene, Draw_BK_Text, Draw_BK_Text_L, Draw_BK_Text_R, Draw_BK_TextInScene, Draw_BK_TextInScene_L, Draw_BK_TextInScene_R, DrawText_L, DrawText_R, DrawTextInScene, DrawTextInScene_L, DrawTextInScene_R, DrawSegmentionText_L, DrawSegmentionText_R, DrawSegmentionTextInScene_L, DrawSegmentionTextInScene_R, DrawTile, FitDrawPicture, DrawPictureInScene, FitDrawPictureInScene, DrawRectPackingInScene, DrawPicturePackingInScene, DrawPictureMatrixPackingInScene, DrawTextPackingInScene, CreateSequenceAnimation, GetOrCreateSequenceAnimation, SequenceAnimationIsOver, ExistsSequenceAnimation, GetNewSequenceFlag, ManualDrawSequenceTexture, DrawSequenceTexture, FitDrawSequenceTexture, DrawSequenceTextureInScene, FitDrawSequenceTextureInScene, CreateParticles, DeleteParticles, FreeAndDeleteParticles, ClearParticles, TotalParticleData, ParticleCount, DrawParticle, DrawParticleInScene, GetTexture, GetTextureName, PrepareTextureOutputState, PrepareFlush, ClearFlush, CopyFlushTo, SetDrawInterfaceAsDefault, GetDrawEngine, Resize, DrawPool, DrawEnginePool, DEVec, DEColorInv, DEColor, DColor2RColor, RColor2DColor, DEAlpha, DERect, Interval2Delta, FitScale, Is_Segmention_Text, ArraySegmentionTextToString, Remove_Segmentation_Text, Extract_Segmentation_Text_To_Single_Line, Extract_Segmention_Text, Get_Cache_Segmention_Text, FreeSegmentionText, CopySegmentionText
### Z.DrawEngine.PictureViewer.pas
- unit: Z.DrawEngine.PictureViewer
- types: TPictureViewerData, TRasterHistogramInfos, TPictureViewerInterface, TRasterHistogramInfo, TRasterHistogramInfoArray, TPictureViewerData_Class, TPictureViewerDataList, TRasterHistogramInfoList, TPictureViewerStyle
- routines: BuildHisComputeTh, UpdateHisComputeTh, Create, Destroy, Update, Busy, WaitThread, Draw, DoDraw, InputPicture, BuildMorphViewData, Clear, Delete, Remove, Count, GetItems, First, Last, FoundPicture, AtPicture, AtPictureOffset, TapDown, TapMove, TapUp, ScaleCamera, ScaleCameraFromWheelDelta, Scale, ComputeDrawBox, Fit, Fit_Next_Draw, Render, Flush
### Z.DrawEngine.ScriptChart.ChartDoc.pas
- unit: Z.DrawEngine.ScriptChart.ChartDoc
- uses: SysUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Data, Z.DrawEngine.Chart.Axis, Z.DrawEngine.Chart.Series, Z.DrawEngine.Chart.Legend, Z.DrawEngine.Chart.Reference, Z.DrawEngine.Chart, { Used for one thing: ScriptChartLoadTextFile, the byte level text reader of, this family. It decides UTF-8 versus system code page once, so a chart with, a Chinese title decodes exactly like a diagram script does. The dependency, runs one way only: the diagram unit never refers to this one. }, Z.DrawEngine.ScriptChart
- types: TScriptChartDoc
- routines: Warn, Fail, ResetDocument, FlushTable, ResolveDataPath, DefaultXColumn, ApplyStatement, ApplyAxis, ApplyLegend, ApplySeries, ApplyReference, ApplyNote, ApplyThemeAtEnd, SetScript, Create, Destroy, LoadText, LoadFile, Parse, Render, Digest, ScriptChartDocIsChartScript, ScriptChartDocKeywords
### Z.DrawEngine.ScriptChart.Markdown.pas
- unit: Z.DrawEngine.ScriptChart.Markdown
- uses: SysUtils, Classes, StrUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Data, Z.DrawEngine.ScriptChart
- types: TScriptMarkdownChartOptions, TScriptMarkdownBlock, TScriptMarkdownBlockArray, TScriptMarkdownReader
- routines: Any, GetBlock, SetText, GetBlockCount, ResetHeadings, PushHeading, GetHeadingLevel, GetHeadingLeaf, GetHeadingPath, AddWarning, ValidateOptions, AddBlock, Create, Destroy, LoadFile, LoadText, Parse, BlockAtLine, ScriptChartMarkdownLanguages, IsScriptChartMarkdownLanguage, ScriptMarkdownNormalize, ScriptMarkdownSplitLines, ScriptMarkdownBlockCaption, ScriptMarkdownBlockFileLine, ScriptMarkdownCreateChart, ScriptMarkdownRenderBlock, ScriptMarkdownApplyOptions
### Z.DrawEngine.ScriptChart.pas
- unit: Z.DrawEngine.ScriptChart
- uses: SysUtils, Classes, StrUtils, Math, Z.Core, Z.Geometry2D, Z.PascalStrings, Z.UnicodeMixedLib, Z.DrawEngine, Z.DrawEngine.Chart.Base, Z.DrawEngine.Chart.Canvas, Z.DrawEngine.Chart.Data
- types: TScriptChartKind, TScriptChartDirection, TScriptChartNodeShape, TScriptChartEdgeStyle, TScriptChartEdgeRoute, TSCEdgeFace, TScriptChartNode, TScriptChartEdge, TScriptChartGroup, TScriptChartNodeArray, TScriptChartEdgeArray, TScriptChartGroupArray, TScriptChartStringArray, TScriptChartIntArray, TScriptChartNodeLayer, TScriptChartLayers, TScriptChartTheme, TScriptChartLayoutInfo, TScriptChartOrdering, TScriptChartPickKind, TScriptChartPick, TScriptChartAnnotation, TScriptChart
- routines: Create, Assign, Color, DisplayLabel, DisplayTitle, Hit, SetScript, SetDirection, SetRoute, ClearGraph, AddWarning, SetError, EnsureNode, EnsureGroup, FindNode, FindEdge, FindGroup, AddEdge, ParseScript, ParseHeaderLine, ParseStatement, ParseSubgraphLine, ParseNoteLine, ApplyPendingNotes, NormalizeAllLabels, ApplyDataBinding, ApplyNodeData, ImportEdgesFromData, FindDataColumn, NodeDataRow, MeasureNode, WrapLabel, DoLayout, BuildRanks, BuildLayers, SweepLayer, OrderLayers, AssignPositions, BuildGroupRects, RouteEdges, RouteOneEdge, RefineLabelPoint, ComputeContentBounds, EffectiveFill, EffectiveStroke, EffectiveText, EffectiveEdgeColor, GroupColorOf, MapPoint, MapRect, ApplyOrderKeys, PaintGroupBoxes, PaintGroupTitles, DrawEdges, DrawNodeShape, DrawNodes, DrawEdgeLabels, DrawChartNote, PrepareChartNote, ModeTextSize, ModeWrap, DrawArrowHead, StrokeDashed, BuildDiagnostics, Destroy, LoadScriptFile, LoadDataCSVFile, LoadDataCSVText, ApplyTheme, ApplyThemeObject, GetNodeCount, GetEdgeCount, GetGroupCount, GetNode, GetEdge, GetGroup, NodeRect, NodeAtDesignPoint, ModeToDesign, RectToMode, PickAtDesign, PickAtMode, PickAtScreen, NodeAtModePoint, CrossingCount, GetChartNoteRect, GetAnnotationCount, GetAnnotation, Parse, Render, DesignToMode, ScriptChartShapeName, ScriptChartShapeFromName, ScriptChartDirectionName, ScriptChartRouteName, ScriptChartKindName, ScriptChartOrderingName, ScriptChartDirectionFromName, ScriptChartRouteFromName, ScriptChartKindFromName, ScriptChartOrderingFromName, ScriptChartDirectionIsValid, ScriptChartRouteIsValid, ScriptChartKindIsValid, ScriptChartOrderingIsValid, ScriptChartLoadTextFile
### Z.DrawEngine.Y4M.pas
- unit: Z.DrawEngine.Y4M
- types: TDrawEngine_YUV4MPEG
- routines: CreateOnFile, CreateOnStream, Destroy, Progress, Flush, FrameCount, Y4MSize, PerSecondFrame
### Z.JLS.BaseCodec.pas
- unit: Z.JLS.BaseCodec
- uses: SysUtils, Z.Core, Z.JLS.Global
- types: TJlsStatusEvent, TJLSBaseCodec
- routines: GetComponents, SetComponents, GetHeight, SetHeight, GetWidth, SetWidth, GetNEAR, SetNEAR, SetMAXVAL, GetMAXVAL, SetT1, SetT2, SetT3, SetAlpha, GetRESET, SetRESET, GetLimit, SetLimit, GetAlpha, GetInputStream, SetInputStream, GetOutputStream, SetOutputStream, SetInterleaveMode, SetRestartInterval, Create, Execute, EffectiveMaxVal, EffectiveThreshold1, EffectiveThreshold2, EffectiveThreshold3, EffectiveResetValue, ReportStatus
### Z.JLS.BitIO.pas
- unit: Z.JLS.BitIO
- uses: SysUtils, Z.Core, Z.JLS.Global
- types: TJlsBitWriter, TJlsBitReader
- routines: EmitByte, FlushRegister, FlushPending, FlushBuffer, Create, StartScan, PutBits, PutOnes, PutZeros, AlignForMarker, EndScan, WriteMarker, FlushToStream, CheckBitAccounting, Fill, IsMarkerAt, Attach, ReadBit, ReadValue, ReadUnaryCode, SkipPaddingAndGotoMarker, ConsumeRestartMarker, AtMarker, MarkerOffset
### Z.JLS.Codec.pas
- unit: Z.JLS.Codec
- uses: Z.Core, Z.JLS.Global, Z.JLS.Encoder, Z.JLS.Decoder
- types: PJlsParameters, TJlsParameters, TJlsCustomParameters
- routines: jpegls_decompress, jpegls_compress
### Z.JLS.Decoder.pas
- unit: Z.JLS.Decoder
- uses: Z.Core, Z.JLS.Global, Z.JLS.BaseCodec, Z.JLS.BitIO, Z.JLS.Jpegmark, Z.JLS.Lossless
- types: TJLSDecoder
- routines: LoadSource, AllocateDestination, StoreDestination, ResetFrameState, ParseAndDecode, DecodeOneScan, Execute
### Z.JLS.Encoder.pas
- unit: Z.JLS.Encoder
- uses: Z.Core, Z.JLS.Global, Z.JLS.BaseCodec, Z.JLS.BitIO, Z.JLS.Jpegmark, Z.JLS.Lossless
- types: TJLSEncoder
- routines: LoadSource, ValidateParameters, BuildScanParams, EncodeOneScan, Execute
### Z.JLS.Global.pas
- unit: Z.JLS.Global
- uses: // SysUtils is required for the Exception class: FPC declares Exception there, // not in the System unit (Delphi declares it in System). Without it the unit, // fails to compile from scratch with "Identifier not found Exception"., //, // Only light weight units are referenced on purpose.  A JPeg-LS codec has no, // business pulling in the geometry / parser / data engine layers: it keeps the, // codec independent and, on FPC 3.2.2, it also avoids triggering the compiler, // defect that appears when Z.Geometry2D is rebuilt as a dependency (see, // `<core-lib>`\Render\JLS\tests\BUILD_NOTES.txt)., SysUtils, Z.Core, Z.PascalStrings, Z.UPascalStrings
- types: Pixel, Int, int64_t, uint32_t, TByteArray, TWordArray, IntArrayAccess, ByteArrayAccess, size_t, uint, short, long, ulong, TBytes, TJlsCustomParameters, TJlsParameters, EJlsError
- routines: JlsError, error, safealloc, safecalloc, IsTrue, Bool_c, ENDIAN8, ENDIAN16, predict, shr_c, JlsClamp, JlsMin, JlsMax, JlsLog2Ceil, JlsComputeRange, JlsComputeMaximumNearLossless, JlsInitializationValueForA, JlsComputeLimit, JlsComputeDefaultParameters, JlsQuantizeGradient, JlsComputePredictedValue, JlsComputeContextId, JlsMapErrorValue, JlsUnmapErrorValue, JlsBitWiseSign, JlsSign, JlsApplySign, JlsApplySignForIndex
### Z.JLS.Jpegmark.pas
- unit: Z.JLS.Jpegmark
- uses: Z.Core, Z.JLS.Global
- types: TJlsJpegMark, TJlsMarkerReader
- routines: GetPosition, SetPosition, Attach, NextMarker, ReadUInt8, ReadUInt16, ReadUInt32, PeekUInt16, Skip
### Z.JLS.Lossless.pas
- unit: Z.JLS.Lossless
- uses: Z.Core, Z.JLS.Global, Z.JLS.BitIO, Z.JLS.Jpegmark, Z.JLS.Melcode
- types: TJlsScanParams, TJlsRegularContext, TJlsRunContext, TJlsLineDoneEvent, TJlsSampleDoneEvent, TJlsDebugInfo, TJLSScanCodec
- routines: ResetState, ClearLines, SwapLines, Quantize, ContextId, CorrectPrediction, PredictedValue, QuantizedError, Reconstruct, ComputeKReg, ComputeKRun, ErrorCorrection, UpdateRegContext, UpdateRunContext, RunContextMap, RunContextError, EncodeMappedValue, DecodeMappedValue, EncodeRegular, DecodeRegular, EncodeRunPixels, DecodeRunPixels, EncodeRunInterruptionPixel, EncodeRunInterruptionComponent, DecodeRunInterruptionPixel, DecodeRunInterruptionComponent, EncodeRunInterruptionError, DecodeRunInterruptionError, IncRunIndex, DecRunIndex, EncodeSampleLine, DecodeSampleLine, EncodeTupleLine, DecodeTupleLine, EncodeRunMode, DecodeRunMode, EncodeRunModeTuple, DecodeRunModeTuple, LoadSourceLine, PrepareDecodeLine, StoreDestLine, SequenceRestartEncode, SequenceRestartDecode, RowByteOffset, ReadSourceSample, WriteDestSample, Create, EncodeScan, DecodeScan
### Z.JLS.Lossy.pas
- unit: Z.JLS.Lossy
- uses: Z.Core, Z.JLS.Global, Z.JLS.Lossless
- types: TJLSLossy
### Z.JLS.Melcode.pas
- unit: Z.JLS.Melcode
### Z.MemoryRaster.CVTOOL.Barcode.pas
- unit: Z.MemoryRaster.CVTOOL.Barcode
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLBarcodeFormat, TByteArray, TCVTOOLBarcodeResult
- routines: DecodeBarcodeLine, DecodeBarcodePlane
### Z.MemoryRaster.CVTOOL.Base.pas
- unit: Z.MemoryRaster.CVTOOL.Base
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster
- types: TCVTOOLGrayMode, TRasterPlane8, BoxSum, TCVTOOLIntegralImage, TCVTOOLFloatMap, TCVTOOLLabelMap
- routines: GetPixel, SetPixel, GetScanLine, Create, Destroy, SetSize, Clear, IsEmpty, PixelCount, Clone, Assign, BuildFromRaster, BuildFromChannel, BuildFromBinaryzation, BuildFromMorphomatics, ToBinaryzation, DrawToRaster, GetSumAt, GetSqSumAt, Index, Build, BoxSum, BoxSqSum, BoxMean, GetValue, SetValue, Fill, GetLabel, SetLabel, CVTOOLClampInt, CVTOOLClampFloat, CVTOOLGrayOfColor
### Z.MemoryRaster.CVTOOL.Bilateral.pas
- unit: Z.MemoryRaster.CVTOOL.Bilateral
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- routines: BilateralFilterPlane, BilateralFilterRaster
### Z.MemoryRaster.CVTOOL.BlobDetector.pas
- unit: Z.MemoryRaster.CVTOOL.BlobDetector
- uses: SysUtils, Math, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Features, Z.MemoryRaster.CVTOOL.ConnectedComponents
- routines: BlobDetectPlane
### Z.MemoryRaster.CVTOOL.Blur.pas
- unit: Z.MemoryRaster.CVTOOL.Blur
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- routines: BoxFilterPlaneTo, BoxFilterPlane, MedianBlurPlaneTo, MedianBlurPlane, BoxFilterRasterTo, BoxFilterRaster, MedianBlurRasterTo, MedianBlurRaster
### Z.MemoryRaster.CVTOOL.Canny.pas
- unit: Z.MemoryRaster.CVTOOL.Canny
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLSmallIntArray
- routines: CannyEdgePlane, CannyEdgeRaster
### Z.MemoryRaster.CVTOOL.Clahe.pas
- unit: Z.MemoryRaster.CVTOOL.Clahe
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- routines: CLAHEPlaneTo, CLAHEPlane, CLAHERasterTo, CLAHERaster
### Z.MemoryRaster.CVTOOL.Color.pas
- unit: Z.MemoryRaster.CVTOOL.Color
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- routines: RasterToHSVTo, RasterToHSV, HSVToRasterTo, HSVToRaster, InRangePlaneTo, InRangePlane, InRangeRasterTo, InRangeRaster
### Z.MemoryRaster.CVTOOL.ConnectedComponents.pas
- unit: Z.MemoryRaster.CVTOOL.ConnectedComponents
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLComponentStat, TCVTOOLIntArray, TCVTOOLInt64Array, TCVTOOLComponentStatArray, TCVTOOLConnectedComponents
- routines: GetLabel, Create, Destroy, Clear, Stat, IsValidLabel, ConnectedComponentsPlane, ConnectedComponentsBinary, ConnectedComponentsRaster, ComponentMask, DrawComponentLabels
### Z.MemoryRaster.CVTOOL.Corner.pas
- unit: Z.MemoryRaster.CVTOOL.Corner
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap, Z.MemoryRaster.CVTOOL.Deriv
- types: TCVTOOLCorner, TCVTOOLCornerArray
- routines: HarrisResponsePlane, MinEigenValPlane, GoodFeaturesToTrackPlane, GoodFeaturesToTrackRaster
### Z.MemoryRaster.CVTOOL.Deriv.pas
- unit: Z.MemoryRaster.CVTOOL.Deriv
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- types: TCVTOOLKernel
- routines: CVTOOLDerivKernels, SobelPlaneTo, SobelPlane, SobelAbsPlaneTo, SobelAbsPlane, SobelRasterTo, SobelRaster
### Z.MemoryRaster.CVTOOL.DistanceTransform.pas
- unit: Z.MemoryRaster.CVTOOL.DistanceTransform
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.ConnectedComponents
- types: TCVTOOLDistanceType
- routines: DistanceTransformPlane, DistanceTransformBinary, DistanceTransformRaster, NormalizeDistanceToRaster, IsInfiniteDistance
### Z.MemoryRaster.CVTOOL.Fast.pas
- unit: Z.MemoryRaster.CVTOOL.Fast
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Features
- types: TCVTOOLFastPattern
- routines: FastDetectPlane, FastDetectRaster
### Z.MemoryRaster.CVTOOL.Features.pas
- unit: Z.MemoryRaster.CVTOOL.Features
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster
- types: TCVTOOLKeyPoint, TCVTOOLKeyPointArray, TCVTOOLDescriptor, TCVTOOLDescriptorArray, TCVTOOLDMatch, TCVTOOLDMatchArray
- routines: MatchDescriptorsL2, DescriptorDistanceSquared, DescriptorNorm
### Z.MemoryRaster.CVTOOL.Gaussian.pas
- unit: Z.MemoryRaster.CVTOOL.Gaussian
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- types: TCVTOOLTaps
- routines: CVTOOLRoundDoubleHalfEven, CVTOOLGaussianTaps, GaussianBlurTapsPlaneTo, GaussianBlurPlaneTo, GaussianBlurPlane, GaussianBlurPlaneSquareTo, GaussianBlurPlaneSquare, GaussianBlurRasterTo, GaussianBlurRaster, GaussianBlurRasterSquareTo, GaussianBlurRasterSquare
### Z.MemoryRaster.CVTOOL.HOG.pas
- unit: Z.MemoryRaster.CVTOOL.HOG
- uses: SysUtils, Math, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLHOGDescriptor
- routines: HOGDescriptorLength, HOGDescriptorPlane
### Z.MemoryRaster.CVTOOL.Hough.pas
- unit: Z.MemoryRaster.CVTOOL.Hough
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap, Z.MemoryRaster.CVTOOL.Deriv
- types: TCVTOOLCircle, TCVTOOLCircleArray
- routines: HoughCirclesPlane, HoughCirclesRaster
### Z.MemoryRaster.CVTOOL.Inpaint.pas
- unit: Z.MemoryRaster.CVTOOL.Inpaint
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLInpaintMethod
- routines: InpaintPlane
### Z.MemoryRaster.CVTOOL.Moments.pas
- unit: Z.MemoryRaster.CVTOOL.Moments
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLMoments, TCVTOOLHuMoments
- routines: PlaneMoments, RasterMoments, HuMomentsOf
### Z.MemoryRaster.CVTOOL.Morph.pas
- unit: Z.MemoryRaster.CVTOOL.Morph
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- types: TCVTOOLStructShape, TCVTOOLMorphOp, TCVTOOLByteArray, TCVTOOLStructElement
- routines: StructElement, StructElementRect, StructElementCross, StructElementEllipse, StructElementFromPlane, StructElementMemberCount, ErodePlaneTo, ErodePlane, DilatePlaneTo, DilatePlane, MorphologyExPlaneTo, MorphologyExPlane, MorphologyExRasterTo, MorphologyExRaster
### Z.MemoryRaster.CVTOOL.Orb.pas
- unit: Z.MemoryRaster.CVTOOL.Orb
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Features, Z.MemoryRaster.CVTOOL.Resize, Z.MemoryRaster.CVTOOL.Fast
- types: TCVTOOLOrbDescriptor, TCVTOOLOrbDescriptorArray, TCVTOOLOrbMatch, TCVTOOLOrbMatchArray
- routines: OrbDetectAndComputePlane, OrbDetectPlane, OrbDescriptorDistance, MatchOrbDescriptorsHamming
### Z.MemoryRaster.CVTOOL.Pyr.pas
- unit: Z.MemoryRaster.CVTOOL.Pyr
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLPyrIntRow, TCVTOOLPyrRing
- routines: PyrDownPlaneTo, PyrDownPlane, PyrUpPlaneTo, PyrUpPlane, PyrDownRasterTo, PyrDownRaster, PyrUpRasterTo, PyrUpRaster, PyrDownWidth, PyrDownHeight
### Z.MemoryRaster.CVTOOL.QRCode.pas
- unit: Z.MemoryRaster.CVTOOL.QRCode
- uses: SysUtils, Math, Z.Core, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLQRByteArray, TCVTOOLQRCodeECCLevel, TCVTOOLQRCodeError, TCVTOOLQRCode, TCVTOOLQRCodeResult
- routines: QRCodeDecodeGrid, QRCodeDecodePlane, QRCodeInit, QRCodeSetModule
### Z.MemoryRaster.CVTOOL.Remap.pas
- unit: Z.MemoryRaster.CVTOOL.Remap
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLBorderMode, TCVTOOLRemapMethod
- routines: CVTOOLBorderIndex, CVTOOLRoundHalfEven, CVTOOLBorderTap, RemapPlaneTo, RemapPlane, RemapRasterTo, RemapRaster
### Z.MemoryRaster.CVTOOL.Resize.pas
- unit: Z.MemoryRaster.CVTOOL.Resize
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLResizeMethod, TCVTOOLResizeIntArray, TCVTOOLResizeDoubleArray, TCVTOOLResizeAxis
- routines: ResizePlaneTo, ResizePlane, ResizeRaster, CVTOOLBuildResizeAxis
### Z.MemoryRaster.CVTOOL.Surf.pas
- unit: Z.MemoryRaster.CVTOOL.Surf
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Features, Z.MemoryRaster.CVTOOL.Resize
- routines: SurfDetectPlane, SurfDetectAndComputePlane, SurfDebugDetMap
### Z.MemoryRaster.CVTOOL.TemplateMatch.pas
- unit: on
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLTemplateMatchMethod, TCVTOOLMatch, TCVTOOLMatchList
- routines: CVTOOLTMMIsNormed, CVTOOLTMMIsSQDIFF, CVTOOLTMMIsCCOEFF, MatchTemplatePlane, MatchTemplateRaster, CVTOOLBestMatch, CVTOOLFindMatches, DrawMatchRect
### Z.MemoryRaster.CVTOOL.Threshold.pas
- unit: Z.MemoryRaster.CVTOOL.Threshold
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base
- types: TCVTOOLAdaptiveMethod, TCVTOOLTapArray
- routines: AdaptiveThresholdPlane, AdaptiveThresholdRaster
### Z.MemoryRaster.CVTOOL.Warp.pas
- unit: Z.MemoryRaster.CVTOOL.Warp
- uses: SysUtils, Math, Types, Z.Core, Z.PascalStrings, Z.MemoryRaster, Z.MemoryRaster.CVTOOL.Base, Z.MemoryRaster.CVTOOL.Remap
- types: TCVTOOLPoint2F, TCVTOOLAffineMatrix
- routines: CVTOOLIdentityAffine, CVTOOLAffineDeterminant, CVTOOLAffineApply, CVTOOLInvertAffine, CVTOOLRotationMatrix2D, CVTOOLGetAffineTransform, WarpAffinePlaneTo, WarpAffinePlane, WarpAffineRasterTo, WarpAffineRaster
### Z.MemoryRaster.DocumentTextDetector.pas
- unit: Z.MemoryRaster.DocumentTextDetector
- uses: Z.FPC.GenericList, SysUtils, Z.Core, Z.Geometry2D, Z.Geometry3D, Z.PascalStrings, Z.UPascalStrings, Z.UnicodeMixedLib, Z.MemoryRaster, Z.Status
- types: TTextDetectorBinarization, TTextDetectorInvert, TTextDetectorWordMode, TTextDetectorScript, TTextDetectorLog, TTextDetectorOptions, TWordData, TWordDataList_, TWordDataList, TLineData, TLineDataList_, TLineDataList
- routines: Init, Validate, Create, Destroy, AddWordData, Remove, Delete, Clear, AddLineData, BuildOverlay, ToText, DocumentTextDetector
### Z.MemoryRaster.JPEG.BitStream.pas
- unit: Z.MemoryRaster.JPEG.BitStream
- types: TBitReader, TMemoryBitReader, TBitWriter, TDryRunBitWriter
- routines: GetStreamPos, SetStreamPos, Create, GetBits, ConsumeBits, RemoveBits, Reset, Reload, HasError, HitMarkerNoBitsLeft, FlushBuffer, CountBits, PutCode, PutCodeExtend, PutBits, Restart
### Z.MemoryRaster.JPEG.Coder.pas
- unit: Z.MemoryRaster.JPEG.Coder
- uses: SysUtils, Z.Core, Z.MemoryStream, Z.PascalStrings, Z.MemoryRaster.JPEG.Type_LIB, Z.MemoryRaster.JPEG.Marker, Z.MemoryRaster.JPEG.MapIterator, Z.MemoryRaster.JPEG.DICT, Z.MemoryRaster.JPEG.BitStream, Z.MemoryRaster.JPEG.ColorTransforms, Z.MemoryRaster.JPEG.Huffman
- types: TJpegCoder, TJpegBlockCoder, TJpegBaselineCoder, TJpegProgressiveCoder, TJpegExtendedCoder
- routines: Create, Clear, Initialize, Encode, Decode, DecodeBlock, Finalize, ForwardDCT, InverseDCT, SamplesFromImage, SamplesToImage, CreateDHTMarker, CorrectBlockStride, BlockstrideForScale, GetBlockstrideParams, McuRowFromBuffer, McuRowToBuffer, SetupMaps, Destroy, DoMcuBlockCount, InitializeDecoderTables, InitializeEncoderTables, DecodeMcu, EncodeMcu, ResetDecoder, ResetEncoder, HandleEndOfStreamError, HandleRestartInterval, HandleHitMarkerError, HandleDNLMarker, ResizeVerticalMcu, EncodeStripStart, EncodeStrip, EncodeStripClose
### Z.MemoryRaster.JPEG.ColorTransforms.pas
- unit: Z.MemoryRaster.JPEG.ColorTransforms
- types: TColorTransform, TColorTransformClass, TNullTransform8bit, TNullTransform16bit, TNullTransform24bit, TNullTransform32bit, TTransformInverseGray8bit, TTransformInvertTriplet24bit, TJfifTransform, TJfifFwdTransform, TJfifInvTransform, TTransformYCbCrToBGR, TTransformYCbCrToBGRA, TTransformYCbCrToGray, TTransformYCbCrAToBGR, TTransformYCbCrKToBGR, TTransformYCbCrKToBGRA, TTransformYCbCrAToBGRA, TTransformCMYKToBGR, TTransformCMYKToBGR_Adobe, TTransformCMYKToBGRA_Adobe, TTransformBGRToCMYK, TTransformBGRAToCMYK, TTransformYCCKToBGR, TTransformYCCKToBGRA, TTransformYCCKToBGR_Adobe, TTransformGrayToBGR, TTransformGrayToBGRA, TTransformGrayAToBGR, TTransformGrayAToBGRA, TTransformRGBToBGRA, TTransformRGBAToBGR, TTransformBGRAToBGR, TTransformBGRToYCbCr, TTransformBGRToGray, TTransformBGRToGrayA, TTransformBGRAToGray, TTransformBGRAToGrayA, TTransformBGRAToYCbCrA, TTransformBGRAToYCbCr, TTransformCIELabToBGR, TTransformITUCIELabToBGR, TTransformCIELabToBGRA, TTransformITUCIELabToBGRA, TYuvTransform, TYuvFwdTransform, TTransformYUVToRGB, TTransformYUVToCMYK, TYuvInvTransform, TTransformRGBToYUV
- routines: Create, DstCellStride, SrcCellStride, Transform, RangeLimitDescale, InitYCbCrTables, InitRGBToYCbCrTables, InitConst, GetBkColor, SetBkColor, Clip, InitScaleFact, InitTables
### Z.MemoryRaster.JPEG.DICT.pas
- unit: Z.MemoryRaster.JPEG.DICT
- types: TJpegDCT, TJpegFDCT, TJpegIDCT, TFDCTMethod, TIDCTMethod
- routines: BuildQuantTableFrom, PerformFDCT, PerformIDCT, InverseDCTIntFast8x8, ForwardDCTIntAccurate8x8, InverseDCTIntAccurate8x8, InverseDCTIntAccurate4x4, InverseDCTIntAccurate2x2, InverseDCTIntAccurate1x1
### Z.MemoryRaster.JPEG.Huffman.pas
- unit: Z.MemoryRaster.JPEG.Huffman
- types: TEntropyCoder, TEntropyCoderList, THuffmanCoder, THuffmanDecoder, T8bitHuffmanDecoder, THuffmanNode, THuffmanNodeList, T8bitHuffmanEncoder, TDCBaselineHuffmanDecoder, TACBaselineHuffmanDecoder, TDCBaselineHuffmanEncoder, TACBaselineHuffmanEncoder, TDCProgressiveHuffmanDecoder, TACProgressiveHuffmanDecoder
- routines: Create, GetItem_, SetItem_, GenerateCodeTable, AddToLookupTable, GenerateLookupTables, Destroy, DoCompare, AddNode, Delete, GetHistogram, OptimiseHuffmanFromHistogram, DecodeMcuBlock, DecodeMcuBlockSkip, EncodeMcuBlock, DecodeProgFirst, DecodeProgRefine
### Z.MemoryRaster.JPEG.Image_LIB.pas
- unit: Z.MemoryRaster.JPEG.Image_LIB
- types: TJpegSaveOptions, TJpegLoadOption, TJpegLoadOptions, TCreateMapEvent, TJpegProvideStripEvent, TJpegImage
- routines: GetExifInfo, GetIptcInfo, GetJfifInfo, GetAdobeAPP14Info, GetICCProfile, SetICCProfile, GetLossless, GetComment, SetComment, GetHeight, GetImageHeight, GetImageWidth, GetWidth, GetBitmapTileSize, BeforeLosslessUpdate, AfterLosslessUpdate, AVI1MarkerCheck, EntropyDecodeSkip, InitializeDecode, LoadMarker, GetColorTransformFromBitmap, GetColorTransformToBitmap, HasSamples, HasCoefficients, VerifyBitmapColorSpaceForSave, AddMinimalMarkersForColorSpaceDetection, Create, Destroy, Clear, Compress, GetBitmapSize, LoadJpeg, LoadFromFile, LoadFromStream, LoadTileBlock, Reload, SaveJpeg, SaveToFile, SaveToStream, SaveBitmapStripByStrip, UpdateBitmap, ExtractMetadata, InjectMetadata, HasBitmap, HasICCProfile, DetectInternalColorSpace, AddMarkers, SetupDefaultHuffmanTables, SetupQuantTables, SetTableMultiplication
### Z.MemoryRaster.JPEG.Lossless.pas
- unit: Z.MemoryRaster.JPEG.Lossless
- uses: Z.Core, Z.PascalStrings, Z.UPascalStrings, Z.MemoryRaster.JPEG.Type_LIB, Z.MemoryRaster.JPEG.Marker
- types: TLosslessAction, TLosslessOperation
- routines: DoBeforeLossless, DoAfterLossless, GetBlockCoder, GetIntensityMapCount, InfoTranspose, MapFlipHorz, MapFlipVert, MapTranspose, MapAdjustDCCoef, MapAdjustDCandACCoef, MapCropMcuBlocks, CoefFlipHorz, CoefFlipVert, CoefTranspose, RemoveDHTMarkers, Create, Clear, Crop, FlipHorizontal, FlipVertical, Rotate90, Rotate180, Rotate270, Transpose, Touch, AdjustBrightness, AdjustBrightnessContrast
### Z.MemoryRaster.JPEG.MapIterator.pas
- unit: Z.MemoryRaster.JPEG.MapIterator
- uses: Z.Core, Z.MemoryRaster.JPEG.Type_LIB
- types: TIteratorMethod, TPixelFormat, TMapIterator
- routines: IsDirect, GetDirection, CopyFrom, First, Next, At, SafeAt, IntAt, SingleAt, IncrementMap, sdPixelFormatToBitCount, sdPixelFormatToByteCount, sdBitCountToPixelFormat
### Z.MemoryRaster.JPEG.Marker.pas
- unit: Z.MemoryRaster.JPEG.Marker
- types: TDHTMarker, TDQTMarker, TDRIMarker, TSOFnMarker, TSOSMarkerInfo, TSOSMarker, Ah, TSOIMarker, TEOIMarker, TRSTMarker, TDNLMarker, TCOMMarker, TJFIFUnits, TJFIFMarker, TAVI1Marker, TEXIFMarker, TG3FAXMarker, TIPTCMarker, TAdobeApp14Marker, TJpegMarkerClassList
- routines: GetMarkerName, ReadMarker, WriteMarker, FindScanComponent, InitSequentialScan, GetComment, SetComment, GetUnits, GetVersion, GetXDensity, GetXThumbnail, GetYDensity, GetYThumbnail, GetIsValid, SaveData, Create, GetTransform, SetTransform, RegisterJpegMarkerClass, FindJpegMarkerClassList
### Z.MemoryRaster.JPEG.pas
- unit: Z.MemoryRaster.JPEG
- uses: Z.Core, Z.PascalStrings, Z.UPascalStrings, Z.Status, Z.MemoryStream, Z.MemoryRaster, Z.MemoryRaster.JPEG.Image_LIB, Z.MemoryRaster.JPEG.Type_LIB, Z.MemoryRaster.JPEG.MapIterator
- types: TJpegPerformance, TMemoryJpegRaster
- routines: ImageCreateMap, ImageUpdate, ImageDebug, GetPerformance, SetPerformance, GetGrayScale, SetGrayScale, GetCompressionQuality, SetCompressionQuality, SetUseTiledDrawing, GetScale, SetScale, GetEmpty, GetHeight, GetWidth, GetDataSize, Create, Destroy, Assign, SetRaster, GetRaster, LoadFromStream, LoadFromFile, LoadTileBlock, SaveToStream, SaveToFile
### Z.MemoryRaster.JPEG.Type_LIB.pas
- unit: Z.MemoryRaster.JPEG.Type_LIB
- uses: SysUtils, Z.Core, Z.PascalStrings, Z.MemoryStream, Z.UnicodeMixedLib, Z.Status
- types: TWarnStyle, TDebugEvent, TUpdateEvent, TJPEG_Base_Object, TJPEG_Persistent, TJpegExternalCMSEvent, TJpegScale, TJpegColorSpace, TJpegDCTCodingMethod, TJpegEncodingMethod, TQuantizationPrecision, TJpegQuality, TCoefBlock, TSampleBlock, TZigZagArray, TIntArray64, TJpegBlockMap, TMCUBlock, THuffmanCode, TDHTMarkerInfo, THuffmanLookupTable, T8bitHuffmanHistogram, TQuantizationTable, TQuantizationTableList, TFrameComponent, TFrameComponentList, TScanComponent, TScanComponentList, TBlockMapList, TJpegTile, TJpegTileList, THuffmanTable, THuffmanTableList, TJpegInfo, TJpegMarker, TJpegMarkerSet, TJpegMarkerClass, TJpegMarkerList, TAPPnMarker, TICCProfileMarker, TJpegICCProfile, TItemCompareEvent, TItemCompareMethod, TPointerCompareMethod, TCustomObjectList, TLuidList, TGuidList, TCustomSortedList, TCustomSorter
- routines: Create, DoDebugOut, CreateDebug, Transpose, GetItem_, CreateMap, SetSize, Resize, ReduceBlockSize, McuBlockCount, TotalBlockCount, GetCoefPointerMCU, GetCoefPointer, GetSamplePointer, FirstCoef, FirstCoefBackup, HasCoefBackup, MakeCoefBackup, ClearCoefBackup, SaveRawValues, IndexByMcuIndex, Delete, GetItems, GetCount, SetCount, Destroy, Clear, GetMarkerName, StoreData, DebugSample, LoadFromStream, SaveToStream, ReadMarker, WriteMarker, ByTag, ByClass, HasMarker, RemoveMarkers, InsertAfter, Add, Insert_At, Extract, GetCurrentMarker, GetMarkerCount, GetData, GetDataLength, SetDataLength, SetCurrentMarker, SetMarkerCount, GetIsValid, LoadFromFile, SaveToFile, ReadFromMarkerList, WriteToMarkerList, sdDebugMessageToString, sdClassName, IntMin, sdGetDivisor, Append, GetLuid, IndexByLuid, NextLuid, HasLuid, RemoveByLuid, GetGuid, IndexByGuid, HasGuid, RemoveByGuid, SetSorted, DoCompare, AddUnique, Find, FindMultiple, Sort, CompareCardinal, CompareInteger, CompareLongWord, CompareInt64, ComparePointer, CompareBool, CompareSingle, CompareDouble, CompareGuid, IsEqualGuid, IsEmptyGuid, NewGuid, sdSortArraySingle, sdSortArrayDouble, sdSortArrayInteger, sdAverageOfArrayInteger, sdMinimumOfArrayInteger, sdMaximumOfArrayInteger, sdMinimumOfArrayDouble, sdMaximumOfArrayDouble, sdWalkingAverageArrayInteger, sdWalkingMedianArrayInteger, sdWalkingAverageArrayDouble, sdWalkingMedianArrayDouble
### Z.MemoryRaster.MorphologyExpression.pas
- unit: Z.MemoryRaster.MorphologyExpression
- uses: Z.FPC.GenericList, TypInfo, Variants, Z.PascalStrings, Z.UPascalStrings, Z.Core, Z.UnicodeMixedLib, Z.ListEngine, Z.Status, Z.Parsing, Z.DFE, Z.MemoryStream, Z.Expression, Z.OpCode, Z.Geometry2D, Z.Geometry3D, Z.MemoryRaster, Z.DrawEngine
- types: TMorphExpStep, TMorphExpSteps, TMorphExp, TMorphExpRunTime, TExp_API, TMorphData, TMorphExpStepList_Decl, TOnRegExternalAPI_C, TOnRegExternalAPI_M, TOnRegExternalAPI_P
- routines: RegInternalAPI, FindStep, MorphExp_Main, MorphExp_Inherited, MorphExp_Token, MorphExp_AssignInput, MorphExp_Sigma, MorphExp_Gradient, MorphExp_Scale, MorphExp_FitSize, MorphExp_BlendBlack, MorphExp_BlendWhite, MorphExp_DrawToRaster, MorphExp_LFBlendRaster, MorphExp_RFBlendRaster, MorphExp_FlipHorz, MorphExp_FlipVert, MorphExp_Rotate, MorphExp_HoughRotate, MorphExp_Raster, MorphExp_CombineMorphToRaster, DoGetPixelSegClassify, DoGetMorphomaticsSegClassify, MorphExp_BuildSegmentation, MorphExp_BinarizationMaxSeg, MorphExp_ProjectionMaxSeg, MorphExp_ProjectionMaxSegAsClip, MorphExp_RemoveSegNoise, MorphExp_BinarizationSeg, MorphExp_ProjectionSeg, MorphExp_BuildMorphomatics, MorphExp_BuildApproximateMorphomatics, Filter_AVG, Filter_WeightedAVG, Filter_GeometricMean, Filter_Median, Filter_Max, Filter_Min, Filter_MiddlePoint, Filter_TruncatedAVG, Filter_Previtt, Filter_Sobel, Filter_Sharr, Filter_Laplace, Transform_Linear, Transform_Log, Transform_Gamma, Transform_HistogramEqualization, Transform_Contrast, Transform_Gradient, Transform_Clamp, Transform_Add, Transform_Sub, Transform_Mul, Transform_Div, Transform_LFCombineAdd, Transform_LFCombineSub, Transform_LFCombineMul, Transform_LFCombineDiv, Transform_RFCombineAdd, Transform_RFCombineSub, Transform_RFCombineMul, Transform_RFCombineDiv, Transform_MorphFromPolygon, Binarization, Binarization_InRange, Binarization_Bernsen, Binarization_FloydSteinbergDithering, Binarization_OTSU, MorphExp_Invert, MorphExp_Dilatation, MorphExp_Erosion, MorphExp_Opening, MorphExp_Closing, MorphExp_OpeningAndClosing, MorphExp_ClosingAndOpening, MorphExp_Skeleton, MorphExp_SetOutput, MorphExp_ViewHistogram, Create, Destroy, MorphExp, Clear, FoundData, Assign, BuildDebugViewer, ResetData, Remove, Delete, FindTokenStep, Reset, InputRaster, AddExp, AddPascalExp, AddCExp, Run, CheckOutData, RegMorphExpExternalAPI, RemoveMorphExpExternalAPI
### Z.MemoryRaster.Motion.pas
- unit: Z.MemoryRaster.Motion
- types: TMVUnit, TMotionSearchMode, TMotionPartition, TMotionCodecMode, TMotionBlockMode, TMotionEncrypt, TMotionVector, TMotionVectorArray, TMotionPlane, TMotionVectorField, TMotionStats, TMotion, TMotionPoolStats, TMotionData, TMotionDataPool_Decl, TMotionFrameHeader, TMotionDataPool
- routines: Clear, IsZero, PixelX, PixelY, Create, Destroy, SetSize, SetSizeAndClear, SwapData, BuildLuma, Assign, GetClamped, Interp_H, Interp_V2, Sample, SampleEighth, Signature, MemorySize, IndexOf, Reset, InRange, GetVector, SetVector, GetSubVector, SetSubVector, GetSubOrigin, Predictor, ValidCount, MeanSAD, GetScratchRef, GetScratchCur, Estimate_Row, ComputeMotionBlock, BuildBlockRaster, ExtractBlock, ComputeMotionDiff, ExtractMotionDiff, SkipThreshold, SearchBlock, EstimateLuma, EstimateMotion, EstimateCoding, DrawMotionField, SceneChangeScore, IsSceneChanged, GetEncrypt, SetEncrypt, GetStreamSize, Prepare_Planes, Build_Source_Planes, Build_Reference_Bytes, Load_Reference_Bytes, Predictor_Of, Block_SAD_To_Source, Write_Block_Record, Code_Intra, Code_Inter, Apply_Block, Accumulate_SSE, Note_Block, Flush_Skip_Run, Parse_Header, Read_Stored_Payload, Decode_Frame, Mark_Coded, SaveToStream, LoadFromStream, Clean, ResetCodec, BuildDiffData, PatchRaster, Header, Motion_Reference_Signature, Motion_YUV420_To_Raster, Motion_Color_To_YUV, Motion_YUV_To_Color
### Z.MemoryRaster.pas
- unit: Z.MemoryRaster
- types: TRColor, TRasterColor, PRasterColor, TRGBA, PRGBA, TBGRA, PBGRA, TRColorArray, TRasterColorArray, PRasterColorArray, TBGR, TRGB, PRGB, TBGRArray, TRGBArray, PRGBArray, TBGRAColorEntry, TRColorEntry, TBGR_Entry, TRGB_Entry, PRGB_Entry, TYIQ, THSI, TCMYK, TRasterColorEntry, PRasterColorEntry, TRColorEntryArray, TRasterColorEntryArray, PRasterColorEntryArray, TArrayOfRColorEntry, TArrayOfRasterColorEntry, TDrawMode, TCombineMode, TByteRaster, TWordRaster, TByteBuffer, TWordBuffer, TMRaster, TMemoryRaster_AggImage, TMemoryRaster_Agg2D, TRasterVertex, TFontRaster, TRasterSerialized, TMorphomaticsValue, TMorphomatics, TMorphologyBinaryzation, TMorphologyClassify, TOnGetPixelSegClassify, TOnGetMorphomaticsSegClassify, TMorphologySegmentation, TMorphologyRCLines, TMorphologyPixel, TMorphPixel, TMorphPix, TMPix, TMorphologyPixelInfo, TRaster, TMorphMath, TMMath, TMorphBin, TMBin, TMorphSeg, TMSeg, TMorphRCLines, TMRCLines, TMRCL, TRasterSaveFormat, TOnGetRasterizationMemory, TRColors_Decl, TRColors, TRasterColors, THoughLine, THoughLineArry, TMemoryRasterClass, TMR_Array, TRasterArray, TMR_Matrix, TMR_2DArray, TMR_2D_Matrix, TMR_Pool, TMR_Critical_Pool, TMR_CPool, TSerialized_History_Pool, TMRaster_Format, TMR_List, TMemoryRasterList, TMR_List_Hash_Pool, TRasterList, TRaster2DMatrix, TMemoryRaster2DMatrix, TByteRasterList, TRasterSerialized_Instance_Pool, TRasterSerialized_Pixel_Model, TSequenceMemoryRaster, TSequenceMemoryRasterClass, TBilerpConsts, TFragmentSampling, TNearestWriteBuffer, TSamplerBlend, TComputeSamplerColor, TFontRasterList, TFontCharDefine, TFontTable, TFontBitRaster, TFontDrawState, TCharacterBoundBox, TCharacterBoundBoxCache, TFontRasterString, TFontRasterChar, TFontRasterArrayString, TFontTextInfo, TFontTextInfos, TFontRasterPool_, TFontRasterPool, TMorphomaticsVector, TMorphomaticsMatrix, TMorphomaticsBits, THistogramData, TMorphFilter, TMorphomaticsDraw, TMorphomaticsList, TMorphMathList, TMorphomaticsPool, TMorphMathPool, TBinaryzationValue, TBinaryzationBits, TBinaryzationOperation, TMorphologyBinaryzationDraw, TMorphologyBinaryzationLineHitAnalysis, TMorphologyBinaryzationList, TMorphBinList, TMorphologyBinaryzationPool, TMorphBinPool, TMorphologyGeoData, TSegmentationGeometry_Decl, TSegmentationGeometry, TMorphologySegData, TMorphologyPool_Decl, TMorphologyPool, TMorphologyPoolList, TMorphologySegMap, TMorphologySegClassifyMap, TConvolutionKernelProc, TMorphologyRCLineStyle, TMorphologyRCLine, TMorphologyRCLineList_Decl, TDiff_Area_Head, TDiagonalDirection
- routines: GetRGB, SetRGB, GetRGBA, SetRGBA, GetExtra, GetVertex, GetFont, SetFont, GetAggImage, GetAgg, GetBits, GetPixel, SetPixel, GetFastPixel, SetFastPixel, GetPixelBGRA, SetPixelBGRA, GetPixelPtr, GetFastPixelPtr, GetScanLine, GetWidth0, GetHeight0, GetWidth0i, GetHeight0i, GetPixelRed, SetPixelRed, GetPixelGreen, SetPixelGreen, GetPixelBlue, SetPixelBlue, GetPixelAlpha, SetPixelAlpha, GetGray, SetGray, GetGrayS, SetGrayS, GetGrayD, SetGrayD, GetPixelF, SetPixelF, GetPixelVec, SetPixelVec, GetPixelLinearMetric, GetPixelLinear, GetPixelYIQ, SetPixelYIQ, GetPixelHSI, SetPixelHSI, GetPixelCMYK, SetPixelCMYK, Create, Destroy, DoChange, ActiveTimeTick, SerializedAndRecycleMemory, UnserializedMemory, Is_Serialized, Get_Serialized_Size, RecycleMemory, ReadyBits, ResetSerialized, Safe_ResetSerialized, SetWorkMemory, IsMemoryMap, IsMapFrom, OpenVertex, CloseVertex, OpenFont, CloseFont, OpenAgg, CloseAgg, FreeAgg, AggActivted, NoUsage, Update, DiscardMemory, SwapInstance, BitsSame, Reset, Clone, CreateMapping, Assign, Clear, MemorySize, GetMD5, GetCRC32, Get_Gradient_L16_MD5, SetSize, SetSizeF, SetSizeV, SetSizeR, SizeOfPoint, SizeOf2DPoint, Size2D, Size0, Empty, BoundsRect, BoundsRect0, BoundsRectV2, BoundsRectV20, BoundsV2Rect4, BoundsV2Rect40, Centroid, Centre, InHere, FlipHorz, FlipVert, Rotate90, Rotate180, Rotate270, Rotate, CalibrateRotate_LineDistance, CalibrateRotate_LineMatched, CalibrateRotate_AVG, CalibrateRotate, NonlinearZoomLine, NonlinearZoomFrom, NonlinearZoom, ZoomLine, ZoomFrom, Zoom, FastBlurZoomFrom, FastBlurZoom, GaussianBlurZoomFrom, GaussianBlurZoom, GrayscaleBlurZoomFrom, GrayscaleBlurZoom, Scale, FastBlurScale, GaussianBlurScale, NonlinearScale, FastBlur_FitScale, GaussianBlur_FitScale, FitScale, FitScaleTo, FitScaleAsNew, NonlinearFitScaleAsNew, InnerFitScale, InnerFitScaleTo, InnerFitScaleAsNew, InnerFitScaleAndFitResizeTo, InnerFitScaleAndFitResizeAsNew, SigmaGaussian, FormatAsBGRA, FormatBGRA, BuildRGB, InputRGB, OutputRGB, FastEncryptGrayscale, EncryptGrayscale, EncryptColor255, EncryptColor65535, DecryptGrayscale, DecryptColor255, DecryptColor65535, ColorReplace, ColorTransparent, ColorBlend, FastGrayscale, Grayscale, Grayscale_Gradient, Gradient, ExtractGray, ExtractRed, ExtractGreen, ExtractBlue, ExtractAlpha, ComputeArea_MinLoss_ScaleSpace_NoEdge_Clip, ComputeAreaScaleSpace_NoEdge_Clip, ComputeAreaScaleSpace, BuildAreaOffset_MinLoss_ScaleSpace, BuildAreaOffsetScaleSpace, BuildAreaCopyAs, Build_Jitter_Fit_Box_Raster, Build_Fit_Box_Raster, FastAreaCopyAs, FastAreaCopyFrom, ExistsColor, FindFirstColor, FindLastColor, FindNearColor, ColorBoundsRectV2, ColorBoundsRect, ConvexHull, NoneColorBoundsRectV2, NoneColorBoundsRect, BlendColor, BlendBlack, Black, Line, LineF, FillRect, DrawRect, DrawTriangle, DrawFlatCross, DrawCross, DrawCrossF, DrawPointListLine, DrawCircle, FillCircle, DrawEllipse, FillEllipse, FillTriangle, FillPolygon, DrawPolygon, DrawPolygonCross, DrawPolygonLine, PixelAtNoneBGBorder, FillNoneBGColorBorder, FillNoneBGColorAlphaBorder, TextSize, DrawText, ComputeDrawTextCoordinate, ComputeTextSize, ComputeTextConvexHull, GetDrawEngineMap, ProjectionTo, Projection, ProjectionPolygonTo, Draw, DrawTo, BuildMorphologySegmentation, BuildMorphomaticsTo, BuildMorphomatics, BuildApproximateMorphomaticsTo, BuildApproximateMorphomatics, DrawMorphomatics, DrawBinaryzation, BuildHistogram, LoadFromBmpStream, LoadFromStream, SaveToStream, SaveToBmp32Stream, SaveToBmp24Stream, SaveToZLibCompressStream, SaveToDeflateCompressStream, SaveToBRRCCompressStream, SaveToJpegLS1Stream, SaveToJpegLS3Stream, SaveToYV12Stream, SaveToFastYV12Stream, SaveToHalfYUVStream, SaveToFastHalfYUVStream, SaveToQuartYUVStream, SaveToFastQuartYUVStream, SaveToJpegYCbCrAStream, SaveToJpegYCbCrStream, SaveToJpegCMYKStream, SaveToJpegGrayStream, SaveToJpegGrayAStream, SaveToGrayscaleStream, SaveToColor255Stream, SaveToColor65535Stream, SaveToPNGStream, SaveToPNG24Stream, LoadFromFile, SaveToBmp32File, SaveToBmp24File, SaveToFile, SaveToZLibCompressFile, SaveToDeflateCompressFile, SaveToBRRCCompressFile, SaveToJpegLS1File, SaveToJpegLS3File, SaveToYV12File, SaveToFastYV12File, SaveToHalfYUVFile, SaveToFastHalfYUVFile, SaveToQuartYUVFile, SaveToFastQuartYUVFile, SaveToJpegYCbCrAFile, SaveToJpegYCbCrFile, SaveToJpegCMYKFile, SaveToJpegGrayFile, SaveToJpegGrayAFile, SaveToGrayscaleFile, SaveToColor255File, SaveToColor65535File, SaveToPNGFile, SaveToPNG24File, Lock, UnLock, Remove, Delete, AddRasterList, AddRaster2DMatrix, BuildArray, Clean, DoFree, Compare_Value, GetNameList, Do_NoSpace, Get_AutoFreeStream, Set_AutoFreeStream, Create_To_File, Create_To_Directory, Write, Read, Get_Raster_Size, Clear_History, Format_Space, StreamSize, SaveToSequenceStream, SequenceFrameRect, ExportSequenceFrame, ReverseSequence, GradientSequence, FrameWidth, FrameHeight, FrameRect2D, FrameRect, Attach, GetImageBlendColor, SetImageBlendColor, GetFillColor, SetFillColor, GetLineColor, SetLineColor, FillLinearGradient, LineLinearGradient, FillRadialGradient, LineRadialGradient, RasterizeTriangle, FillFragment, NewWriterBuffer, internal_Draw, BeginUpdate, EndUpdate, FillPoly, FragRasterIsNull, Add, ClearFragRaster, Build, ValidChar, GetBox, ComputeBoundBox, IsVisibled, BuildRaster, ExportRaster, CharSize, TextWidth, TextHeight, ComputeDrawBoundBox, ComputeDrawCoordinate, DrawBit, BuildText, BuildEffectText, BuildEffectText_Edge, Get_Font_List, FindMedian, FastSort, FreeBits, FillValue, FillRandomValue, FillValueFromPolygon, SwapData, BuildViewer, BuildViewerFile, GetHistogramData, BuildHistogramTo, DrawLine, FillBox, BuildHoughLine, Width0, Height0, Average, WeightedAVG, GeometricMean, Median, Maximum, Minimum, MiddlePoint, TruncatedAVG, Previtt, Sobel, Sharr, Laplace, ProcessFilter, Linear, Logarithms, Gamma, HistogramEqualization, Contrast, Clamp, Invert, ADD_, SUB_, MUL_, DIV_, Dilatation, Erosion, Opening, Closing, OpeningAndClosing, ClosingAndOpening, Binarization, Binarization_InRange, Binarization_Bernsen, Binarization_FloydSteinbergDithering, Binarization_OTSU, AnalysisBox, AnalysisLine, Process, SetConvolutionSize, ValueSum, LineHitSum, BoxHitSum, IfThenSet, Skeleton, OR_, AND_, XOR_, Print, InsertGeo, AddGeo, AddSeg, SortY, Left, Top, Width, Height, PixelSum, Area, BuildBinaryzation, FillToBinaryzation, BuildDatamap, BuildClipDatamap, BuildClipMap, BuildVertex, BuildConvexHull, BuildLines, IsGroup, IsEdge, ScanEdge, BuildGeometryV1, BuildGeometryV2, BuildGeometry, BuildConvolutionGeometry, NewMorphologySegData, FindPool, GetOrCreatePool, AddToGroup, GetPools, GetItems, ResetSource, PrepareMap, InternalFillMap, ExtractSegLinkToGroup, DoGetPixelSegClassify, BuildSegmentation, DoGetMorphomaticsSegClassify, GetClassifyMap, UpdateMorphologyPool, MergeOverlapSegmentation, RemoveNoise, Count, AddRCLine, SumLine, BuildFormulaBox, New_Custom_Raster, Wait_SystemFont_Init, Raster_Global_Parallel, ClampInt, ClampByte3, ClampByte, RoundAsByte, DisposeRasterArray, BlendBlock, BlockTransfer, FillRasterColor, CopyRasterColor, RandomRasterColor, RandomRasterColorF, RasterColor, RasterColorInv, RasterAlphaColor, RasterAlphaColorF, RasterColorF, RasterColor2F, RasterColor2Vec4, RasterColor2Vector4, RasterColor2Vec3, RasterColor2Vector3, RasterColor2FastGray, RasterColor2Gray, RasterColor2GrayS, RasterColor2GrayD, SetRasterColorAlpha, FillRColor, CopyRColor, RandomRColor, RandomRColorF, RColor, RColorInv, RAlphaColor, RAlphaColorF, RColorF, RColor2F, RColor2Vec4, RColor2Vector4, RColor2Vec3, RColor2Vector3, RColor2FastGray, RColor2Gray, RColor2GrayS, RColor2GrayD, SetRColorAlpha, RColorDistanceMax, RColorDistanceSum, RColorDistance, RColorDistanceByte, RColorGradient, RColorGrayGradient, RGBA2BGRA, BGRA2RGBA, RGBA2RGB, RGBA2BGR, RGB2BGR, BGR2RGB, RGB2RGBA, SwapBR, MaxRGBComponent, MaxRGBIndex, MinRGBComponent, MinRGBIndex, RColorToApproximateMorph, RColorToMorph, MorphToRColor, FillColorTable, FindColorIndex, FindColor255Index, FindColor65535Index, AggColor, ComputeSize, Compute_Diff_Area, Build_NULL_Diff_Data, Build_Diff_Data, Extract_Diff_Data, FastBlur, GaussianBlur, GrayscaleBlur, Antialias32, HistogramEqualize, RemoveRedEyes, Sepia32, Sharpen, AddColorNoise32, AddMonoNoise32, Diagonal, GrayscaleToAlpha, AlphaToGrayscale, IntensityToAlpha, ReversalAlpha, RGBToGrayscale, FillBlackGrayBackgroundTexture, ColorToTransparent, BuildSequenceFrame, GetSequenceFrameRect, GetSequenceFrameOutput, AnalysisColors, BlendReg, BlendMem, BlendRegEx, BlendMemEx, BlendLine, BlendLineEx, CombineReg, CombineMem, CombineLine, MergeReg, MergeRegEx, MergeMem, MergeMemEx, MergeLine, MergeLineEx, jls_RasterToRaw3, jls_RasterToRaw1, jls_GrayRasterToRaw1, EncodeJpegLSRasterToStream3, EncodeJpegLSRasterToStream1, DecodeJpegLSRasterFromStream, EncodeJpegLSGrayRasterToStream, DecodeJpegLSGrayRasterFromStream, BuildRasterHoughLine, BuildMorphHoughLine, BuildBinHoughLine, DocumentRotationDetected_MaxMatched, DocumentRotationDetected_MaxDistance, DocumentRotationDetected_AVG, YV12ToRasterization, RasterizationToYV12, HalfYUVToRasterization, RasterizationToHalfYUV, QuartYUVToRasterization, RasterizationToQuartYUV, SaveByteRasterToStream, LoadByteRasterFromStream, SaveWordRasterToStream, LoadWordRasterFromStream, ClassifyMapFillVacancy, ClassifyMapConvolution, BinaryzationOperation_To_Str, Str_To_BinaryzationOperation, TestRasterSavePerformance
### Z.MemoryRaster.PNG.pas
- unit: Z.MemoryRaster.PNG
- types: TPNG_Output_Format
- routines: IsPNG, LoadRasterFromPNG, TryLoadRasterFromPNG, TryLoadRasterFromPNGEx, SaveRasterToPNG, SaveRasterToPNGEx, TrySaveRasterToPNG, TrySaveRasterToPNGEx
### Z.MemoryRaster.WEBP.pas
- unit: Z.MemoryRaster.WEBP
- uses: SysUtils, Classes, Z.Core, Z.MemoryRaster
- types: TWebP_Kind, TWebP_Info
- routines: WebP_Is_Stream, WebP_Probe_Stream, TryLoadRasterFromWebPEx, TrySaveRasterToWebPEx
### Z.Sound.pas
- unit: Z.Sound
- uses: Z.FPC.GenericList, System.IOUtils, Z.Core, Z.MemoryStream, Z.UnicodeMixedLib, Z.Cadencer, Z.ZDB, Z.ZDB.HashField_LIB, Z.PascalStrings, Z.UPascalStrings, Z.ListEngine
- types: TzSound, TSoundEngineClass
- routines: DoPrepareMusic, DoPlayMusic, DoStopMusic, DoPrepareAmbient, DoPlayAmbient, DoStopAmbient, DoPrepareSound, DoPlaySound, DoStopSound, DoStopAll, DoIsPlaying, SaveSoundAsLocalFile, SoundReadyOk, CadencerProgress, Create, Destroy, PrepareMusic, PlayMusic, StopMusic, PrepareAmbient, PlayAmbient, StopAmbient, PrepareSound, PlaySound, StopSound, StopAll, Progress, SoundEngine
### Z.ZDB2.Raster.pas
- unit: Z.ZDB2.Raster
- types: TZDB2_List_Raster, TZDB2_Raster, TZDB2_Big_List_Raster_Decl__, TZDB2_Raster_Class, TOnCreate_ZDB2_Raster
- routines: Create, Destroy, Progress, Load, Flush, RecycleMemory, Remove, GetData, DoNoSpace, GetAutoFreeStream, SetAutoFreeStream, Do_Free, Clear, NewDataFrom, NewData, ExtractTo, Push_To_Recycle_Pool, Free_Recycle_Pool, Count, Repeat_, Invert_Repeat_
