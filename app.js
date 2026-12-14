(() => {
  if (!window.d3) return;

  const nmds = [
    {"id":"1","x":-0.8405542572,"y":-0.7158226729,"A1":2.8,"group":"SF"},
    {"id":"2","x":-0.5048476977,"y":-0.4089408226,"A1":3.5,"group":"BF"},
    {"id":"3","x":-0.0826668488,"y":-0.4366750834,"A1":4.3,"group":"SF"},
    {"id":"4","x":-0.1156200177,"y":-0.5222423181,"A1":4.2,"group":"SF"},
    {"id":"5","x":-0.6265389770,"y":-0.0867003316,"A1":6.3,"group":"HF"},
    {"id":"6","x":-0.5426884681,"y":0.1131519469,"A1":4.3,"group":"HF"},
    {"id":"7","x":-0.5402918304,"y":-0.0582103471,"A1":2.8,"group":"HF"},
    {"id":"8","x":0.2811587887,"y":-0.1668353552,"A1":4.2,"group":"HF"},
    {"id":"9","x":0.1105790091,"y":-0.4425771942,"A1":3.7,"group":"HF"},
    {"id":"10","x":-0.5169694330,"y":0.0273770964,"A1":3.3,"group":"BF"},
    {"id":"11","x":-0.3383050954,"y":0.3508162070,"A1":3.5,"group":"BF"},
    {"id":"12","x":0.4424756326,"y":-0.3641135643,"A1":5.8,"group":"SF"},
    {"id":"13","x":0.4186361518,"y":-0.5833478694,"A1":6.0,"group":"SF"},
    {"id":"14","x":0.9433137709,"y":0.4760769288,"A1":9.3,"group":"NM"},
    {"id":"15","x":0.8959981550,"y":0.2223620457,"A1":11.5,"group":"NM"},
    {"id":"16","x":1.0810871623,"y":-0.1796516537,"A1":5.7,"group":"SF"},
    {"id":"17","x":-0.8599398328,"y":0.9871030276,"A1":4.0,"group":"NM"},
    {"id":"18","x":-0.1771998977,"y":0.5234148829,"A1":4.6,"group":"NM"},
    {"id":"19","x":-0.0700310348,"y":1.0121385830,"A1":3.7,"group":"NM"},
    {"id":"20","x":1.0424047202,"y":0.2526764942,"A1":3.5,"group":"NM"}
  ];

  const r2Data = [
    {label: "Management", short: "Management", value: 0.34161},
    {label: "A1", short: "A1", value: 0.10256},
    {label: "Management × A1", short: "Mgmt × A1", value: 0.13705},
    {label: "Residual", short: "Residual", value: 0.41878}
  ];

  const alphaData = [
    {habitat: "OldHigh", short: "OH", mean: 3.63860},
    {habitat: "OldLow", short: "OL", mean: 3.87641},
    {habitat: "OldSlope", short: "OS", mean: 3.88712},
    {habitat: "Swamp", short: "SW", mean: 4.00378},
    {habitat: "Young", short: "YG", mean: 3.24673}
  ];

  const groups = {
    BF: {color: "var(--viz-series-1)", shape: d3.symbolCircle},
    HF: {color: "var(--viz-series-2)", shape: d3.symbolSquare},
    NM: {color: "var(--viz-series-3)", shape: d3.symbolTriangle},
    SF: {color: "var(--viz-series-4)", shape: d3.symbolDiamond}
  };
  const visible = new Set(Object.keys(groups));

  function makeSvg(container, width, height, label) {
    const titleId = `${container.id}-title`;
    const svg = d3.select(container)
      .append("svg")
      .attr("viewBox", `0 0 ${width} ${height}`)
      .attr("role", "img")
      .attr("aria-labelledby", titleId);
    svg.append("title").attr("id", titleId).text(label);
    return svg;
  }

  function addTitle(mark, text) {
    mark.append("title").text(text);
    return mark;
  }

  function drawNmds() {
    const container = document.querySelector("#nmds-chart");
    if (!container) return;
    container.replaceChildren();

    const width = Math.max(container.clientWidth, 290);
    const compact = width < 430;
    const height = compact ? 330 : 410;
    const margin = {top: 12, right: 18, bottom: 56, left: 56};
    const innerW = width - margin.left - margin.right;
    const innerH = height - margin.top - margin.bottom;
    const svg = makeSvg(container, width, height, "Dune 群落二维 NMDS，按 Management 分组");
    const plot = svg.append("g")
      .attr("transform", `translate(${margin.left},${margin.top})`);
    const x = d3.scaleLinear()
      .domain(d3.extent(nmds, d => d.x))
      .nice()
      .range([0, innerW]);
    const y = d3.scaleLinear()
      .domain(d3.extent(nmds, d => d.y))
      .nice()
      .range([innerH, 0]);

    plot.append("g")
      .attr("class", "grid")
      .call(d3.axisLeft(y).ticks(compact ? 4 : 5).tickSize(-innerW).tickFormat(""))
      .call(g => g.selectAll("line").attr("class", "gridline"))
      .call(g => g.select(".domain").remove());

    svg.append("g")
      .attr("class", "axis")
      .attr("transform", `translate(${margin.left},${margin.top + innerH})`)
      .call(d3.axisBottom(x).ticks(compact ? 4 : 5).tickSizeOuter(0));
    svg.append("g")
      .attr("class", "axis")
      .attr("transform", `translate(${margin.left},${margin.top})`)
      .call(d3.axisLeft(y).ticks(compact ? 4 : 5).tickSizeOuter(0));
    svg.append("text")
      .attr("x", margin.left + innerW / 2)
      .attr("y", height - 12)
      .attr("text-anchor", "middle")
      .text("NMDS1");
    svg.append("text")
      .attr("transform", `translate(16,${margin.top + innerH / 2}) rotate(-90)`)
      .attr("text-anchor", "middle")
      .text("NMDS2");

    const active = nmds.filter(d => visible.has(d.group));
    Object.keys(groups).forEach(group => {
      const points = active.filter(d => d.group === group);
      if (points.length < 3) return;
      const hull = d3.polygonHull(points.map(d => [x(d.x), y(d.y)]));
      if (!hull) return;
      plot.append("path")
        .attr("d", `M${hull.join("L")}Z`)
        .attr("fill", groups[group].color)
        .attr("fill-opacity", 0.07)
        .attr("stroke", groups[group].color)
        .attr("stroke-width", 1.4)
        .attr("pointer-events", "none");
    });

    const marks = plot.append("g")
      .selectAll("path")
      .data(active)
      .join("path")
      .attr("d", d => d3.symbol().type(groups[d.group].shape).size(78)())
      .attr("transform", d => `translate(${x(d.x)},${y(d.y)})`)
      .attr("fill", d => groups[d.group].color)
      .attr("stroke", "var(--border)")
      .attr("stroke-width", 1)
      .attr("tabindex", 0);
    addTitle(marks, d => `样本 ${d.id} · ${d.group} · A1 ${d.A1} cm · NMDS (${d.x.toFixed(2)}, ${d.y.toFixed(2)})`);

    plot.append("g")
      .selectAll("circle")
      .data(active)
      .join("circle")
      .attr("cx", d => x(d.x))
      .attr("cy", d => y(d.y))
      .attr("r", 16)
      .attr("fill", "transparent")
      .on("mouseenter", (_, d) => {
        marks.filter(t => t.id === d.id)
          .attr("transform", `translate(${x(d.x)},${y(d.y)}) scale(1.25)`);
      })
      .on("mouseleave", (_, d) => {
        marks.filter(t => t.id === d.id)
          .attr("transform", `translate(${x(d.x)},${y(d.y)})`);
      });
  }

  function drawR2() {
    const container = document.querySelector("#r2-chart");
    if (!container) return;
    container.replaceChildren();

    const width = Math.max(container.clientWidth, 290);
    const height = 390;
    const margin = {top: 12, right: 52, bottom: 54, left: width < 420 ? 92 : 126};
    const innerW = width - margin.left - margin.right;
    const innerH = height - margin.top - margin.bottom;
    const svg = makeSvg(container, width, height, "Dune PERMANOVA 各项的 R² 贡献");
    const plot = svg.append("g")
      .attr("transform", `translate(${margin.left},${margin.top})`);
    const x = d3.scaleLinear()
      .domain([0, d3.max(r2Data, d => d.value) * 1.2])
      .nice()
      .range([0, innerW]);
    const y = d3.scaleBand()
      .domain(r2Data.map(d => d.label))
      .range([0, innerH])
      .padding(0.3);

    svg.append("g")
      .attr("class", "axis")
      .attr("transform", `translate(${margin.left},${margin.top + innerH})`)
      .call(d3.axisBottom(x).ticks(5).tickSizeOuter(0));
    svg.append("g")
      .attr("class", "axis")
      .attr("transform", `translate(${margin.left},${margin.top})`)
      .call(d3.axisLeft(y).tickSizeOuter(0).tickFormat(
        d => r2Data.find(item => item.label === d).short
      ));
    svg.append("text")
      .attr("x", margin.left + innerW / 2)
      .attr("y", height - 10)
      .attr("text-anchor", "middle")
      .text("R²");

    const bars = plot.selectAll("rect")
      .data(r2Data)
      .join("rect")
      .attr("x", 0)
      .attr("y", d => y(d.label))
      .attr("width", d => x(d.value))
      .attr("height", y.bandwidth())
      .attr("rx", 3)
      .attr("fill", d => d.label === "Residual" ? "var(--muted-fill)" : "var(--viz-series-1)");
    addTitle(bars, d => `${d.label}: R² = ${d.value.toFixed(3)}`);

    plot.selectAll(".value")
      .data(r2Data)
      .join("text")
      .attr("class", "value")
      .attr("x", d => Math.min(innerW - 2, x(d.value) + 5))
      .attr("y", d => y(d.label) + y.bandwidth() / 2 + 4)
      .attr("text-anchor", d => x(d.value) > innerW - 34 ? "end" : "start")
      .text(d => d.value.toFixed(3));
  }

  function drawAlpha() {
    const container = document.querySelector("#alpha-chart");
    if (!container) return;
    container.replaceChildren();

    const width = Math.max(container.clientWidth, 290);
    const height = 390;
    const margin = {top: 18, right: 16, bottom: 58, left: 54};
    const innerW = width - margin.left - margin.right;
    const innerH = height - margin.top - margin.bottom;
    const svg = makeSvg(container, width, height, "BCI 五个生境的平均 Shannon 多样性");
    const plot = svg.append("g")
      .attr("transform", `translate(${margin.left},${margin.top})`);
    const x = d3.scaleBand()
      .domain(alphaData.map(d => d.habitat))
      .range([0, innerW])
      .padding(0.22);
    const y = d3.scaleLinear()
      .domain([0, d3.max(alphaData, d => d.mean) * 1.12])
      .nice()
      .range([innerH, 0]);

    svg.append("g")
      .attr("class", "axis")
      .attr("transform", `translate(${margin.left},${margin.top + innerH})`)
      .call(d3.axisBottom(x).tickSizeOuter(0).tickFormat(
        d => width < 430 ? alphaData.find(item => item.habitat === d).short : d
      ));
    svg.append("g")
      .attr("class", "axis")
      .attr("transform", `translate(${margin.left},${margin.top})`)
      .call(d3.axisLeft(y).ticks(5).tickSizeOuter(0));
    svg.append("text")
      .attr("x", margin.left + innerW / 2)
      .attr("y", height - 10)
      .attr("text-anchor", "middle")
      .text("Habitat");
    svg.append("text")
      .attr("transform", `translate(16,${margin.top + innerH / 2}) rotate(-90)`)
      .attr("text-anchor", "middle")
      .text("Mean Shannon diversity");

    const bars = plot.selectAll("rect")
      .data(alphaData)
      .join("rect")
      .attr("x", d => x(d.habitat))
      .attr("y", d => y(d.mean))
      .attr("width", x.bandwidth())
      .attr("height", d => innerH - y(d.mean))
      .attr("rx", 3)
      .attr("fill", "var(--viz-series-1)");
    addTitle(bars, d => `${d.habitat}: mean Shannon = ${d.mean.toFixed(2)}`);

    plot.selectAll(".value")
      .data(alphaData)
      .join("text")
      .attr("class", "value")
      .attr("x", d => x(d.habitat) + x.bandwidth() / 2)
      .attr("y", d => y(d.mean) - 7)
      .attr("text-anchor", "middle")
      .text(d => d.mean.toFixed(2));
  }

  const drawAll = () => {
    drawNmds();
    drawR2();
    drawAlpha();
  };

  document.querySelectorAll("[data-group]").forEach(button => {
    button.addEventListener("click", () => {
      const group = button.dataset.group;
      if (visible.has(group)) visible.delete(group);
      else visible.add(group);
      button.setAttribute("aria-pressed", visible.has(group) ? "true" : "false");
      drawNmds();
    });
  });

  drawAll();
  const observer = new ResizeObserver(drawAll);
  ["#nmds-chart", "#r2-chart", "#alpha-chart"].forEach(selector => {
    const element = document.querySelector(selector);
    if (element) observer.observe(element);
  });
})();
