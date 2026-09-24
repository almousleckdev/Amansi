package com.amansi.catalog.interfaces;

import com.amansi.catalog.application.ProductService;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.TenantId;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/catalog/products")
public class ProductController {

    private final ProductService service;

    public ProductController(ProductService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public ProductResponse create(@Valid @RequestBody CreateProductRequest request) {
        var product = service.create(
            currentBusinessId(), request.categoryId(), request.name(), request.description(),
            request.basePrice().toDomain());
        return ProductResponse.from(product);
    }

    @GetMapping
    public List<ProductResponse> list() {
        return service.listByBusiness(currentBusinessId()).stream().map(ProductResponse::from).toList();
    }

    @GetMapping("/{productId}")
    public ProductResponse get(@PathVariable UUID productId) {
        return ProductResponse.from(service.findById(productId));
    }

    @PutMapping("/{productId}/name")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void rename(@PathVariable UUID productId, @Valid @RequestBody RenameProductRequest request) {
        service.rename(productId, request.name());
    }

    @PutMapping("/{productId}/description")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void updateDescription(@PathVariable UUID productId, @Valid @RequestBody UpdateDescriptionRequest request) {
        service.updateDescription(productId, request.description());
    }

    @PutMapping("/{productId}/price")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void updatePrice(@PathVariable UUID productId, @Valid @RequestBody UpdatePriceRequest request) {
        service.updatePrice(productId, request.price().toDomain());
    }

    @PutMapping("/{productId}/category")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changeCategory(@PathVariable UUID productId, @Valid @RequestBody ChangeCategoryRequest request) {
        service.changeCategory(productId, request.categoryId());
    }

    @PostMapping(value = "/{productId}/images", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    public ProductImageResponse addImage(@PathVariable UUID productId, @RequestParam("image") MultipartFile image) {
        return ProductImageResponse.from(service.addImage(productId, image));
    }

    @DeleteMapping("/{productId}/images/{imageId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeImage(@PathVariable UUID productId, @PathVariable UUID imageId) {
        service.removeImage(productId, imageId);
    }

    @PostMapping("/{productId}/activate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void activate(@PathVariable UUID productId) {
        service.activate(productId);
    }

    @PostMapping("/{productId}/deactivate")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deactivate(@PathVariable UUID productId) {
        service.deactivate(productId);
    }

    @PostMapping("/{productId}/option-groups")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void addOptionGroup(@PathVariable UUID productId, @Valid @RequestBody AddOptionGroupRequest request) {
        service.addOptionGroup(productId, request.toDomain());
    }

    @PutMapping("/{productId}/option-groups/{optionGroupId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void replaceOptionGroup(
            @PathVariable UUID productId, @PathVariable UUID optionGroupId, @Valid @RequestBody AddOptionGroupRequest request) {
        service.replaceOptionGroup(productId, optionGroupId, request.toDomain());
    }

    @DeleteMapping("/{productId}/option-groups/{optionGroupId}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void removeOptionGroup(@PathVariable UUID productId, @PathVariable UUID optionGroupId) {
        service.removeOptionGroup(productId, optionGroupId);
    }

    private TenantId currentBusinessId() {
        return TenantContext.current().orElseThrow(MissingTenantContextException::new);
    }
}
