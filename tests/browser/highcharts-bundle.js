(async () => {
  const check = (condition, message) => { if (!condition) throw Error(message); };
  const chart = id => HighcharterWidget.getChart(id);
  const pause = () => new Promise(resolve => setTimeout(resolve, 100));
  const charts = Highcharts.charts.filter(Boolean);
  check(Highcharts.version === window.expectedHighchartsVersion, 'Unexpected bundled version');
  check(charts.every(c => c.hasRendered), 'An incomplete widget was created');

  const sorted = chart('sorted').series[0];
  check(sorted.points.find(p => p.name === 'High').x === 0,
    'data-sorting module is missing: highest value was not sorted first');
  sorted.setData([{name: 'Low', y: 5}, {name: 'High', y: 3}, {name: 'Middle', y: 2}]);
  check(sorted.points.find(p => p.name === 'Low').x === 0,
    'dataSorting failed after setData');

  for (const id of ['gauge', 'solid', 'polar']) {
    const c = chart(id);
    check(c.series.every(s => s.points.every(p => p.graphic &&
      Number.isFinite(p.plotX) && Number.isFinite(p.plotY))), id + ' did not draw');
    check(!c.container.innerHTML.includes('NaN'), id + ' has invalid geometry');
    const width = c.chartWidth;
    c.setSize(width - 80, 280, false);
    c.setSize(width, 320, false);
    check(!c.container.innerHTML.includes('NaN'), id + ' failed after resize');
  }
  const solid = chart('solid');
  check(Math.abs(solid.series[0].points[0].shapeArgs.innerR /
    solid.series[0].points[0].shapeArgs.r - 0.6) < 0.001,
    'Percentage solid gauge radii were not preserved');
  check(solid.series[1].points[0].shapeArgs.r === 40 &&
    solid.series[1].points[0].shapeArgs.innerR === 20,
    'Numeric solid gauge radii do not use v13 pixel units');

  const label = chart('html').series[0].points[0].dataLabel;
  check(label.text.element.tagName === 'DIV' &&
    label.text.element.querySelector('strong') &&
    label.text.element.getBoundingClientRect().height > 20,
    'Multiline useHTML label is missing or has the old wrapper');
  label.hide();
  check(getComputedStyle(label.text.element).visibility === 'hidden',
    'useHTML label did not hide');
  label.show();

  const first = chart('first'), second = chart('second'), isolated = chart('isolated');
  const point = first.series[0].points[2];
  first.pointer.runPointActions({
    chartX: first.plotLeft + point.plotX,
    chartY: first.plotTop + point.plotY
  }, point);
  check(!second.tooltip.isHidden && second.tooltip.label.element.textContent.includes('A') &&
    second.tooltip.label.element.textContent.includes('B') && second.xAxis[0].cross,
    'hc_connect shared tooltip/crosshair did not follow the first widget: ' +
      JSON.stringify({sourceX: first.hoverPoint?.x, hidden: second.tooltip.isHidden,
        text: second.tooltip.label?.element.outerHTML, crosshair: !!second.xAxis[0].cross}));
  check(isolated.tooltip.isHidden, 'hc_connect crossed connection groups');
  for (const index of [0, 2, 4, 6]) {
    const next = first.series[0].points[index];
    first.pointer.runPointActions({
      chartX: first.plotLeft + next.plotX,
      chartY: first.plotTop + next.plotY
    }, next);
    check(second.series.every(s => {
      const active = s.points.filter(p => p.state === 'hover');
      return active.length === 1 && active[0].x === next.x;
    }), 'hc_connect left a trail of highlighted peer points');
  }
  first.pointer.reset();
  check(second.tooltip.isHidden, 'hc_connect did not clear the peer tooltip');
  check(second.series.every(s => !s.state && s.points.every(p => p.state !== 'hover')),
    'hc_connect did not clear peer hover or inactive states on mouse leave');
  const reverse = second.series[0].points[2];
  second.pointer.runPointActions({
    chartX: second.plotLeft + reverse.plotX,
    chartY: second.plotTop + reverse.plotY
  }, reverse);
  check(first.hoverPoint?.x === reverse.x && !first.tooltip.isHidden,
    'hc_connect did not hand hover back to the original widget');
  second.pointer.reset();
  check(first.series.every(s => s.points.every(p => p.state !== 'hover')),
    'hc_connect left highlights after reverse hover');

  first.xAxis[0].setExtremes(2, 5, true, false);
  check(second.xAxis[0].userMin === 2 && second.xAxis[0].userMax === 5 &&
    second.resetZoomButton && isolated.xAxis[0].userMin === undefined,
    'hc_connect zoom did not propagate correctly');
  first.zoomOut();
  check(second.xAxis[0].userMin == null && second.xAxis[0].userMax == null &&
    !second.resetZoomButton, 'hc_connect zoom reset failed');
  first.series[0].legendItem.label.element.dispatchEvent(
    new MouseEvent('click', {bubbles: true}));
  check(!first.series[0].visible && !second.series[0].visible &&
    isolated.series[0].visible, 'hc_connect legend visibility failed: ' +
      JSON.stringify([first, second, isolated].map(c => c.series[0].visible)));
  first.series[0].legendItem.label.element.dispatchEvent(
    new MouseEvent('click', {bubbles: true}));

  check(first.accessibility && !first.accessibility.zombie &&
    first.renderTo.querySelector('[aria-label]'), 'Accessibility was not initialized');
  const svg = await first.exporting.getSVG();
  check(svg.includes('<svg') && svg.includes('A'), 'SVG export is empty');
  check(first.exporting.getCSV().includes('A'), 'CSV export is empty');
  const htmlSVG = await chart('html').exporting.getSVG();
  check(htmlSVG.includes('HTML label'), 'useHTML label missing from exported SVG');
  await first.exporting.exportChart({type: 'image/png',
    filename: location.pathname.endsWith('/mixed.html') ? 'mixed-export' : 'base-export'});

  const tools = chart('tools');
  check(!!tools === location.pathname.endsWith('/mixed.html'),
    'Unexpected Stock Tools presence on the validation page');
  if (tools) {
    check(tools.stockTools?.guiEnabled && tools.stockTools.listWrapper &&
      !first.stockTools?.guiEnabled, 'Stock Tools leaked into an ordinary chart');
    const button = tools.renderTo.querySelector('.highcharts-indicators');
    button.click();
    check(tools.renderTo.querySelector('.highcharts-popup')?.offsetHeight > 0,
      'Stock Tools indicator dialog did not open');
    tools.renderTo.querySelector('.highcharts-popup-close').click();
    const sma = tools.addSeries({type: 'sma', linkedTo: 'passengers'});
    check(sma.getColumn('y').length > 0, 'Stock Tools SMA has no calculated values');
    sma.remove();
    const stockSVG = await tools.exporting.getSVG();
    check(stockSVG.includes('<svg'), 'Stock Tools SVG export failed');
  }
  await pause();
  return 'sorting, gauges/polar resize, useHTML, hc_connect, accessibility, export and Stock Tools passed';
})()
