type NumberedStepsProps = {
  title: string;
  steps: string[];
};

export function NumberedSteps({ title, steps }: NumberedStepsProps) {
  return (
    <>
      <h2 className="text-2xl font-extrabold text-forest-950">{title}</h2>
      <ol className="mt-6 space-y-4">
        {steps.map((step, index) => (
          <li key={step} className="flex gap-4 text-lg text-forest-900/85">
            <span className="grid size-8 shrink-0 place-items-center rounded-full bg-forest-900 text-sm font-bold text-white">
              {index + 1}
            </span>
            <span>{step}</span>
          </li>
        ))}
      </ol>
    </>
  );
}
